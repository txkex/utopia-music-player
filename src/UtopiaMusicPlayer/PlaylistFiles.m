#import "Common.h"

// Playlist files from other players and servers: M3U / M3U8, PLS, XSPF, WPL, ASX, and an iTunes / Music "Library.xml"
// (or single-playlist XML) export. The format is worked out from the contents, not the file name.
// Each entry is then matched to a song in the library: by Jellyfin id when the path has one, otherwise by title and artist,
// falling back to the file name and the folders around it (Artist/Album/01 Title.flac).

#pragma mark - Text helpers

static NSString *TextOf(NSData *d) {
  if (!d.length) return nil;
  const unsigned char *b = d.bytes; NSString *s = nil;
  if (d.length >= 2 && ((b[0] == 0xFF && b[1] == 0xFE) || (b[0] == 0xFE && b[1] == 0xFF))) s = [[NSString alloc] initWithData:d encoding:NSUTF16StringEncoding];
  if (!s) s = [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding];
  if (!s) s = [[NSString alloc] initWithData:d encoding:NSWindowsCP1252StringEncoding]; // older M3U files from Windows players
  if (!s) s = [[NSString alloc] initWithData:d encoding:NSISOLatin1StringEncoding];
  if ([s hasPrefix:@"﻿"]) s = [s substringFromIndex:1];
  return s;
}
static NSString *Trim(NSString *s) { return [s stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]; }

// Loose form for comparing names: no case, accents, spaces or punctuation ("Beyoncé – Halo!" -> "beyoncehalo").
static NSString *Norm(NSString *s) {
  if (!s.length) return @"";
  NSString *f = [[s stringByReplacingOccurrencesOfString:@"&" withString:@" and "]
                 stringByFoldingWithOptions:NSCaseInsensitiveSearch | NSDiacriticInsensitiveSearch locale:nil];
  static NSCharacterSet *junk; static dispatch_once_t once;
  dispatch_once(&once, ^{ junk = NSCharacterSet.alphanumericCharacterSet.invertedSet; });
  return [[f componentsSeparatedByCharactersInSet:junk] componentsJoinedByString:@""];
}
// "Song (Remastered 2011) [Live]" -> "Song"
static NSString *NoBrackets(NSString *s) {
  if (!s.length) return @"";
  return Trim([s stringByReplacingOccurrencesOfString:@"\\s*[\\(\\[][^\\)\\]]*[\\)\\]]" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, s.length)]);
}
static NSMutableDictionary *Entry(void) { return [NSMutableDictionary dictionary]; }
// "Artist - Title" into the two parts (only when both sides have something).
static void SplitArtistTitle(NSString *s, NSMutableDictionary *e) {
  NSRange r = [s rangeOfString:@" - "];
  if (r.location != NSNotFound && r.location > 0 && NSMaxRange(r) < s.length) {
    e[@"artist"] = Trim([s substringToIndex:r.location]); e[@"title"] = Trim([s substringFromIndex:NSMaxRange(r)]);
    e[@"full"] = Trim(s); // also tried whole, for titles that contain " - "
  } else if (Trim(s).length) e[@"title"] = Trim(s);
}

#pragma mark - Formats

static NSArray *ParseM3U(NSString *text, NSString *name) { // also plain text: one path or "Artist - Title" per line
  NSMutableArray *entries = [NSMutableArray array]; NSMutableDictionary *pending = nil; NSString *listName = nil;
  for (NSString *raw in [text componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet]) {
    NSString *line = Trim(raw); if (!line.length) continue;
    if ([line hasPrefix:@"#EXTINF:"]) {
      NSString *rest = [line substringFromIndex:8]; NSRange c = [rest rangeOfString:@","];
      pending = Entry();
      if (c.location != NSNotFound) {
        double d = [[rest substringToIndex:c.location] doubleValue]; if (d > 0) pending[@"dur"] = @(d);
        SplitArtistTitle([rest substringFromIndex:c.location + 1], pending);
      }
    } else if ([line hasPrefix:@"#PLAYLIST:"]) listName = Trim([line substringFromIndex:10]);
    else if ([line hasPrefix:@"#EXTALB:"]) { if (!pending) pending = Entry(); pending[@"album"] = Trim([line substringFromIndex:8]); }
    else if ([line hasPrefix:@"#EXTART:"]) { if (!pending) pending = Entry(); pending[@"artist"] = Trim([line substringFromIndex:8]); }
    else if ([line hasPrefix:@"#"]) continue;
    else { NSMutableDictionary *e = pending ?: Entry(); e[@"path"] = line; [entries addObject:e]; pending = nil; }
  }
  return @[@{@"name": listName.length ? listName : name, @"entries": entries}];
}

static NSArray *ParsePLS(NSString *text, NSString *name) {
  NSMutableDictionary<NSNumber *, NSMutableDictionary *> *byN = [NSMutableDictionary dictionary];
  NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"^(File|Title|Length)(\\d+)\\s*=\\s*(.*)$" options:NSRegularExpressionCaseInsensitive error:nil];
  for (NSString *raw in [text componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet]) {
    NSString *line = Trim(raw);
    NSTextCheckingResult *m = [re firstMatchInString:line options:0 range:NSMakeRange(0, line.length)]; if (!m) continue;
    NSString *key = [line substringWithRange:[m rangeAtIndex:1]].lowercaseString, *val = Trim([line substringWithRange:[m rangeAtIndex:3]]);
    NSNumber *n = @([[line substringWithRange:[m rangeAtIndex:2]] integerValue]);
    NSMutableDictionary *e = byN[n]; if (!e) { e = Entry(); byN[n] = e; }
    if ([key isEqual:@"file"]) e[@"path"] = val;
    else if ([key isEqual:@"title"]) SplitArtistTitle(val, e);
    else if (val.doubleValue > 0) e[@"dur"] = @(val.doubleValue);
  }
  NSMutableArray *entries = [NSMutableArray array];
  for (NSNumber *n in [byN.allKeys sortedArrayUsingSelector:@selector(compare:)]) [entries addObject:byN[n]];
  return @[@{@"name": name, @"entries": entries}];
}

// XSPF (<track><location/><title/><creator/><album/><duration ms/></track>), WPL (<media src=""/>), ASX (<entry><ref href=""/></entry>).
@interface XMLListReader : NSObject <NSXMLParserDelegate>
@property (nonatomic, strong) NSMutableArray *entries; @property (nonatomic, copy) NSString *name;
@end
@implementation XMLListReader { NSMutableDictionary *_cur; NSMutableString *_text; }
- (instancetype)init { self = [super init]; _entries = [NSMutableArray array]; _text = [NSMutableString string]; return self; }
- (void)parser:(NSXMLParser *)p didStartElement:(NSString *)el namespaceURI:(NSString *)ns qualifiedName:(NSString *)q attributes:(NSDictionary *)a {
  NSString *e = el.lowercaseString; [_text setString:@""];
  if ([e isEqual:@"track"] || [e isEqual:@"entry"]) _cur = Entry();
  else if ([e isEqual:@"media"] && a[@"src"]) { NSMutableDictionary *m = Entry(); m[@"path"] = a[@"src"]; [_entries addObject:m]; }
  else if ([e isEqual:@"ref"] && _cur && (a[@"href"] ?: a[@"HREF"])) _cur[@"path"] = a[@"href"] ?: a[@"HREF"];
}
- (void)parser:(NSXMLParser *)p foundCharacters:(NSString *)s { [_text appendString:s]; }
- (void)parser:(NSXMLParser *)p didEndElement:(NSString *)el namespaceURI:(NSString *)ns qualifiedName:(NSString *)q {
  NSString *e = el.lowercaseString, *t = Trim(_text);
  if ([e isEqual:@"track"] || [e isEqual:@"entry"]) { if (_cur.count) [_entries addObject:_cur]; _cur = nil; }
  else if (_cur && t.length) {
    if ([e isEqual:@"location"]) _cur[@"path"] = t;
    else if ([e isEqual:@"title"]) _cur[@"title"] = t;
    else if ([e isEqual:@"creator"] || [e isEqual:@"author"]) _cur[@"artist"] = t;
    else if ([e isEqual:@"album"]) _cur[@"album"] = t;
    else if ([e isEqual:@"duration"] && t.doubleValue > 0) _cur[@"dur"] = @(t.doubleValue / 1000); // XSPF: milliseconds
  } else if ([e isEqual:@"title"] && !self.name.length && t.length) self.name = t; // the playlist's own title
  [_text setString:@""];
}
@end

// iTunes / Music "Library.xml" (every playlist) or a single exported playlist: Tracks + Playlists in a property list.
static NSArray *ParseITunes(NSData *data, NSString *name) {
  NSDictionary *root = [NSPropertyListSerialization propertyListWithData:data options:0 format:NULL error:nil];
  if (![root isKindOfClass:NSDictionary.class]) return nil;
  NSDictionary *tracks = [root[@"Tracks"] isKindOfClass:NSDictionary.class] ? root[@"Tracks"] : @{};
  NSArray *pls = [root[@"Playlists"] isKindOfClass:NSArray.class] ? root[@"Playlists"] : @[];
  NSMutableArray *out = [NSMutableArray array];
  for (NSDictionary *pl in pls) {
    if (![pl isKindOfClass:NSDictionary.class]) continue;
    if ([pl[@"Master"] boolValue] || pl[@"Distinguished Kind"] || [pl[@"Folder"] boolValue] || (pl[@"Visible"] && ![pl[@"Visible"] boolValue])) continue;
    NSMutableArray *entries = [NSMutableArray array];
    for (NSDictionary *it in pl[@"Playlist Items"]) {
      if (![it isKindOfClass:NSDictionary.class]) continue;
      NSDictionary *t = tracks[[NSString stringWithFormat:@"%@", it[@"Track ID"]]]; if (![t isKindOfClass:NSDictionary.class]) continue;
      NSMutableDictionary *e = Entry();
      if (t[@"Name"]) e[@"title"] = t[@"Name"]; if (t[@"Artist"]) e[@"artist"] = t[@"Artist"]; if (t[@"Album"]) e[@"album"] = t[@"Album"];
      if (t[@"Location"]) e[@"path"] = t[@"Location"]; if ([t[@"Total Time"] doubleValue] > 0) e[@"dur"] = @([t[@"Total Time"] doubleValue] / 1000);
      [entries addObject:e];
    }
    if (entries.count) [out addObject:@{@"name": [pl[@"Name"] description] ?: name, @"entries": entries}];
  }
  return out;
}

#pragma mark - Matching

@interface SongIndex : NSObject
@property (nonatomic, strong) NSArray<Track *> *songs;
@end
@implementation SongIndex {
  NSMutableDictionary<NSString *, Track *> *_ids, *_ta;
  NSMutableDictionary<NSString *, NSMutableArray<Track *> *> *_t, *_tb;
}
- (instancetype)initWithSongs:(NSArray<Track *> *)songs {
  self = [super init]; _songs = songs;
  _ids = [NSMutableDictionary dictionary]; _ta = [NSMutableDictionary dictionary]; _t = [NSMutableDictionary dictionary]; _tb = [NSMutableDictionary dictionary];
  for (Track *s in songs) {
    if (s.itemId.length) _ids[s.itemId.lowercaseString] = s;
    NSString *t = Norm(s.title), *tb = Norm(NoBrackets(s.title)); if (!t.length) continue;
    for (NSString *a in @[Norm(s.artist), Norm(s.albumArtist)]) if (a.length && !_ta[[t stringByAppendingFormat:@"|%@", a]]) _ta[[t stringByAppendingFormat:@"|%@", a]] = s;
    if (!_t[t]) _t[t] = [NSMutableArray array]; [_t[t] addObject:s];
    if (tb.length) { if (!_tb[tb]) _tb[tb] = [NSMutableArray array]; [_tb[tb] addObject:s]; }
  }
  return self;
}
// The best of several songs with the same title: the artist or album agrees, or the length is within a few seconds.
- (Track *)pick:(NSArray<Track *> *)list artists:(NSArray<NSString *> *)artists album:(NSString *)album dur:(double)dur {
  if (list.count == 1) return list.firstObject;
  for (Track *s in list) {
    NSString *a = Norm(s.artist), *aa = Norm(s.albumArtist);
    for (NSString *x in artists) if (x.length >= 3 && ((a.length && ([a containsString:x] || [x containsString:a])) || (aa.length && ([aa containsString:x] || [x containsString:aa])))) return s;
  }
  if (album.length) for (Track *s in list) if ([Norm(s.album) isEqualToString:album]) return s;
  if (dur > 0) for (Track *s in list) if (s.duration > 0 && fabs(s.duration - dur) < 3) return s;
  return artists.count ? nil : list.firstObject; // an artist was named and none agree: better to leave it out than guess wrong
}
- (Track *)find:(NSDictionary *)e {
  NSString *path = e[@"path"];
  // 1. A Jellyfin id anywhere in the path or link (…/Items/<id>/…, /Audio/<id>/stream, a GUID with dashes).
  if (path.length) {
    NSString *flat = [path stringByReplacingOccurrencesOfString:@"-" withString:@""];
    NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:@"[0-9a-fA-F]{32}" options:0 error:nil];
    for (NSTextCheckingResult *m in [re matchesInString:flat options:0 range:NSMakeRange(0, flat.length)]) {
      Track *s = _ids[[flat substringWithRange:m.range].lowercaseString]; if (s) return s;
    }
  }
  // 2. Titles and artists to try: what the file says, then what the file name and folders say.
  NSMutableArray<NSArray<NSString *> *> *tries = [NSMutableArray array]; // (title, artist)
  NSMutableArray<NSString *> *artists = [NSMutableArray array];
  if ([e[@"artist"] length]) [artists addObject:Norm(e[@"artist"])];
  if ([e[@"title"] length]) [tries addObject:@[e[@"title"], e[@"artist"] ?: @""]];
  if ([e[@"full"] length]) [tries addObject:@[e[@"full"], @""]];
  if (path.length) {
    NSString *p = path;
    if ([p rangeOfString:@"://"].location != NSNotFound) { NSURL *u = [NSURL URLWithString:p] ?: [NSURL URLWithString:[p stringByAddingPercentEncodingWithAllowedCharacters:NSCharacterSet.URLQueryAllowedCharacterSet]]; if (u.path.length) p = u.path; }
    p = [[p stringByReplacingOccurrencesOfString:@"\\" withString:@"/"] stringByRemovingPercentEncoding] ?: p;
    NSArray *comps = [p.pathComponents filteredArrayUsingPredicate:[NSPredicate predicateWithFormat:@"length > 0 AND SELF != '/'"]];
    NSString *whole = [comps.lastObject stringByDeletingPathExtension] ?: @"", *file = whole;
    file = [file stringByReplacingOccurrencesOfString:@"^(\\d{1,2}[-.])?\\d{1,3}(\\s*[-._]\\s*|\\s+)" withString:@"" options:NSRegularExpressionSearch range:NSMakeRange(0, file.length)]; // "1-03 ", "03 - ", "03. "
    NSString *dirArtist = comps.count >= 3 ? comps[comps.count - 3] : @"";
    if (dirArtist.length) [artists addObject:Norm(dirArtist)];
    if (file.length) {
      NSMutableDictionary *split = Entry(); SplitArtistTitle(file, split);
      if (split[@"artist"]) { [tries addObject:@[split[@"title"], split[@"artist"]]]; [artists addObject:Norm(split[@"artist"])]; }
      [tries addObject:@[file, dirArtist]];
      if (![whole isEqualToString:file]) [tries addObject:@[whole, dirArtist]]; // a title that starts with a number ("99 Problems")
    }
  }
  NSString *album = Norm(e[@"album"]); double dur = [e[@"dur"] doubleValue];
  for (NSArray<NSString *> *tr in tries) { // exact title + artist first
    NSString *t = Norm(tr[0]), *a = Norm(tr[1]); if (!t.length || !a.length) continue;
    Track *s = _ta[[t stringByAppendingFormat:@"|%@", a]] ?: _ta[[Norm(NoBrackets(tr[0])) stringByAppendingFormat:@"|%@", a]]; if (s) return s;
  }
  for (NSArray<NSString *> *tr in tries) { // then by title alone, choosing among same-named songs
    NSArray *list = _t[Norm(tr[0])] ?: _tb[Norm(NoBrackets(tr[0]))]; if (!list.count) continue;
    Track *s = [self pick:list artists:artists album:album dur:dur]; if (s) return s;
  }
  return nil;
}
@end

@implementation PlaylistFiles

+ (NSString *)folder {
  NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
  NSString *dir = [[docs stringByAppendingPathComponent:@"Utopia"] stringByAppendingPathComponent:@"Playlists"];
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return dir;
}

+ (NSArray<NSDictionary *> *)listsInData:(NSData *)data name:(NSString *)fileName error:(NSString **)err {
  NSString *name = fileName.stringByDeletingPathExtension.length ? fileName.stringByDeletingPathExtension : @"Imported Playlist";
  NSString *text = TextOf(data);
  if (!text.length) { if (err) *err = @"That file is empty or can't be read."; return nil; }
  NSString *head = Trim([text substringToIndex:MIN((NSUInteger)4000, text.length)]).lowercaseString;
  NSArray *lists = nil;
  if ([head containsString:@"<plist"]) lists = ParseITunes(data, name);
  else if ([head hasPrefix:@"<"]) {
    XMLListReader *r = [XMLListReader new]; NSXMLParser *p = [[NSXMLParser alloc] initWithData:data]; p.delegate = r;
    if (![p parse] && !r.entries.count) { if (err) *err = @"That file isn't a playlist Utopia can read."; return nil; }
    lists = @[@{@"name": r.name.length ? r.name : name, @"entries": r.entries}];
  } else if ([head hasPrefix:@"[playlist]"]) lists = ParsePLS(text, name);
  else lists = ParseM3U(text, name);
  NSMutableArray *out = [NSMutableArray array];
  for (NSDictionary *l in lists) if ([l[@"entries"] count]) [out addObject:l];
  if (!out.count && err) *err = @"No songs were found in that file.";
  return out.count ? out : nil;
}

+ (NSArray<NSDictionary *> *)match:(NSArray<NSDictionary *> *)entries songs:(NSArray<Track *> *)songs {
  static SongIndex *idx; // built once per library list, reused for every playlist in the same import
  @synchronized (self) {
    if (!idx || idx.songs != songs) idx = [[SongIndex alloc] initWithSongs:songs];
    NSMutableArray *items = [NSMutableArray array];
    for (NSDictionary *e in entries) {
      Track *t = [idx find:e]; if (!t.uid) continue;
      [items addObject:@{@"uid": t.uid, @"title": t.title ?: @"", @"artist": t.artist ?: @"", @"album": t.album ?: @"", @"dur": @(t.duration)}];
    }
    return items;
  }
}
@end
