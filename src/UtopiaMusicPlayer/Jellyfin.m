#import "Common.h"

static NSString *const kClientName = @"Utopia Music Player";
static NSString *const kDeviceId = @"utopia-music-player-ipod";
static const NSInteger kPageSize = 2000; // songs per request; the whole library is fetched page by page, so 20,000+ is fine
static const int kPageRetries = 2;

// Containers iOS decodes natively, so the server hands the file over untouched (lossless stays lossless):
// MP3, AAC/M4A, ALAC (lives inside m4a), FLAC, WAV, AIFF, CAF. Anything else (Ogg Vorbis/Opus, WMA, APE, WavPack, DSD...)
// isn't in this list, so Jellyfin transcodes it to MP3 on the fly.
static NSString *const kDirectPlay = @"mp3,aac,m4a,m4b,mp4,alac,flac,wav,aiff,aif,caf";

static double Dbl(id v) { return [v respondsToSelector:@selector(doubleValue)] ? [v doubleValue] : 0; }

// Jellyfin reports an item's container as the file extension (or an ffprobe list like "mov,mp4,m4a,3gp").
static NSString *ContainerName(id c) {
  if (![c isKindOfClass:NSString.class] || ((NSString *)c).length == 0) return nil;
  NSString *l = [(NSString *)c lowercaseString];
  if ([l containsString:@"m4a"]) return @"M4A";
  return [[l componentsSeparatedByString:@","].firstObject uppercaseString];
}

// "FLAC 24/96", "ALAC 16/44.1", "WAV 16/44.1", "MP3 320 kbps"
static NSString *QualityLabel(NSDictionary *s, NSString *container) {
  NSString *codec = [s[@"Codec"] isKindOfClass:NSString.class] ? [s[@"Codec"] lowercaseString] : @"";
  NSString *c = container.lowercaseString ?: @"", *name = nil; BOOL lossless = YES;
  if ([codec hasPrefix:@"pcm"]) name = [c containsString:@"aif"] ? @"AIFF" : @"WAV";
  else if ([codec isEqual:@"flac"]) name = @"FLAC";
  else if ([codec isEqual:@"alac"]) name = @"ALAC";
  else if ([codec isEqual:@"ape"]) name = @"APE";
  else if ([codec isEqual:@"wavpack"]) name = @"WavPack";
  else if ([codec hasPrefix:@"dsd"]) name = @"DSD";
  else {
    lossless = NO;
    if ([codec isEqual:@"mp3"]) name = @"MP3";
    else if ([codec isEqual:@"aac"]) name = @"AAC";
    else if ([codec isEqual:@"opus"]) name = @"Opus";
    else if ([codec isEqual:@"vorbis"]) name = @"Vorbis";
    else if ([codec hasPrefix:@"wma"]) name = @"WMA";
    else if (codec.length) name = codec.uppercaseString;
  }
  if (!name) return nil;
  if (lossless) {
    double depth = Dbl(s[@"BitDepth"]), rate = Dbl(s[@"SampleRate"]);
    if (depth > 0 && rate > 0) return [NSString stringWithFormat:@"%@ %g/%g", name, depth, rate / 1000];
    if (rate > 0) return [NSString stringWithFormat:@"%@ %g kHz", name, rate / 1000];
    return name;
  }
  double br = Dbl(s[@"BitRate"]);
  return br > 0 ? [NSString stringWithFormat:@"%@ %d kbps", name, (int)(br / 1000 + .5)] : name;
}

// Where the saved copy of the library list lives (Application Support, so it survives until you clear it in Settings).
static NSString *LibraryCachePath(void) {
  NSString *dir = NSSearchPathForDirectoriesInDomains(NSApplicationSupportDirectory, NSUserDomainMask, YES).firstObject;
  [[NSFileManager defaultManager] createDirectoryAtPath:dir withIntermediateDirectories:YES attributes:nil error:nil];
  return [dir stringByAppendingPathComponent:@"jellyfin_library.json"];
}

@implementation Jellyfin {
  NSString *_server, *_userName, *_uid, *_token;
}
+ (instancetype)shared {
  static Jellyfin *s; static dispatch_once_t t;
  dispatch_once(&t, ^{
    s = [Jellyfin new];
    NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
    s->_server = [d stringForKey:@"jf_server"]; s->_uid = [d stringForKey:@"jf_uid"]; s->_token = [d stringForKey:@"jf_token"];
    s->_userName = [d stringForKey:@"jf_user"];
  });
  return s;
}
- (BOOL)loggedIn { return _token.length > 0; }
- (NSString *)authHeader {
  return [NSString stringWithFormat:@"MediaBrowser Client=\"%@\", Device=\"iPod touch\", DeviceId=\"%@\", Version=\"1.1\"", kClientName, kDeviceId];
}
- (void)loginServer:(NSString *)server user:(NSString *)u pass:(NSString *)p done:(void (^)(NSString *))done {
  NSString *s = [server stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet];
  if (![s containsString:@"://"]) s = [@"http://" stringByAppendingString:s];
  while ([s hasSuffix:@"/"]) s = [s substringToIndex:s.length - 1];
  NSURL *url = [NSURL URLWithString:[s stringByAppendingString:@"/Users/AuthenticateByName"]];
  if (!url || u.length == 0) { done(@"Check the server address and username"); return; }
  NSMutableURLRequest *r = [NSMutableURLRequest requestWithURL:url];
  r.HTTPMethod = @"POST"; r.timeoutInterval = 15;
  [r setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
  [r setValue:[self authHeader] forHTTPHeaderField:@"X-Emby-Authorization"];
  r.HTTPBody = [NSJSONSerialization dataWithJSONObject:@{@"Username": u, @"Pw": p ?: @""} options:0 error:nil];
  [[[NSURLSession sharedSession] dataTaskWithRequest:r completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
    NSDictionary *j = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    NSString *tok = [j isKindOfClass:NSDictionary.class] ? j[@"AccessToken"] : nil;
    dispatch_async(dispatch_get_main_queue(), ^{
      if (!tok) { done(err ? err.localizedDescription : @"Login failed (wrong username or password?)"); return; }
      self->_server = s; self->_token = tok; self->_uid = j[@"User"][@"Id"]; self->_userName = u;
      NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
      [d setObject:s forKey:@"jf_server"]; [d setObject:tok forKey:@"jf_token"]; [d setObject:self->_uid forKey:@"jf_uid"]; [d setObject:u forKey:@"jf_user"];
      done(nil);
    });
  }] resume];
}
- (void)signOut {
  _token = nil; _uid = nil;
  NSUserDefaults *d = [NSUserDefaults standardUserDefaults];
  [d removeObjectForKey:@"jf_token"]; [d removeObjectForKey:@"jf_uid"]; // the server address and username stay so signing back in is quick
}

#pragma mark - URLs

// Stream or download URL. kbps 0 = the original file when iOS can play its format (otherwise the server converts to 320 kbps MP3);
// kbps > 0 = the server converts to MP3 at that bitrate. Songs already at or below the bitrate are sent as they are.
- (NSURL *)streamURLForItem:(NSString *)iid kbps:(NSInteger)kbps {
  if (!iid.length || !_server.length || !_token.length) return nil;
  NSString *rate = kbps > 0
    ? [NSString stringWithFormat:@"AudioBitRate=%ld&MaxStreamingBitrate=%ld", (long)kbps * 1000, (long)kbps * 1000]
    : @"AudioBitRate=320000&MaxStreamingBitrate=140000000";
  return [NSURL URLWithString:[NSString stringWithFormat:
    @"%@/Audio/%@/universal?UserId=%@&DeviceId=%@&api_key=%@&Container=%@&AudioCodec=mp3&%@&TranscodingContainer=mp3&TranscodingProtocol=http",
    _server, iid, _uid, kDeviceId, _token, kDirectPlay, rate]];
}
- (NSURL *)streamURLFor:(Track *)t {
  if (!t.itemId.length) return t.url;
  return [self streamURLForItem:t.itemId kbps:QualityKbps([Settings intFor:@"streamQuality"])] ?: t.url;
}
- (NSURL *)artURLForId:(NSString *)artId {
  if (!artId.length || !_server.length || !_token.length) return nil;
  return [NSURL URLWithString:[NSString stringWithFormat:@"%@/Items/%@/Images/Primary?api_key=%@", _server, artId, _token]];
}
- (BOOL)isNative:(Track *)t {
  NSString *tok = [t.quality.lowercaseString componentsSeparatedByString:@" "].firstObject;
  if (!tok.length) return YES; // format not known yet
  return [[kDirectPlay componentsSeparatedByString:@","] containsObject:tok];
}

#pragma mark - Library list

// "2024-05-01T12:34:56.1234567Z" -> seconds since 1970 (0 when missing). Only the first 19 characters matter.
static NSTimeInterval JellyfinDate(id v) {
  if (![v isKindOfClass:NSString.class] || [v length] < 19) return 0;
  static NSDateFormatter *f; static dispatch_once_t once;
  dispatch_once(&once, ^{
    f = [NSDateFormatter new]; f.locale = [NSLocale localeWithLocaleIdentifier:@"en_US_POSIX"];
    f.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0]; f.dateFormat = @"yyyy-MM-dd'T'HH:mm:ss";
  });
  @synchronized (f) { return [f dateFromString:[v substringToIndex:19]].timeIntervalSince1970; }
}

- (Track *)trackFromItem:(NSDictionary *)i {
  Track *t = [Track new];
  t.itemId = i[@"Id"]; t.uid = [@"jf:" stringByAppendingString:t.itemId ?: @""];
  t.title = i[@"Name"] ?: @"Unknown";
  t.artist = [i[@"Artists"] firstObject] ?: @"Unknown Artist";
  t.album = i[@"Album"] ?: @"Unknown Album";
  t.albumArtist = i[@"AlbumArtist"] ?: t.artist;
  t.disc = [i[@"ParentIndexNumber"] integerValue]; t.number = [i[@"IndexNumber"] integerValue];
  t.duration = [i[@"RunTimeTicks"] doubleValue] / 1e7;
  NSString *aid = i[@"AlbumId"];
  t.key = aid ?: [NSString stringWithFormat:@"%@|%@", t.album, t.albumArtist];
  t.artId = i[@"AlbumPrimaryImageTag"] ? aid : (i[@"ImageTags"][@"Primary"] ? i[@"Id"] : nil);
  t.artURL = [self artURLForId:t.artId];
  t.url = [self streamURLFor:t]; // the Player asks again each time a song starts, so changing the quality setting takes effect immediately
  t.quality = ContainerName(i[@"Container"]); // refined to the real codec/bit depth by -describe: once the track plays
  t.year = [i[@"ProductionYear"] integerValue];
  t.added = JellyfinDate(i[@"DateCreated"]);
  return t;
}

- (void)fetchProgress:(BOOL (^)(NSInteger, NSInteger))progress done:(void (^)(NSArray<Track *> *, NSString *))done {
  [self fetchPage:0 retries:kPageRetries all:[NSMutableArray array] seen:[NSMutableSet set] progress:progress done:done];
}
- (void)fetchPage:(NSInteger)start retries:(int)retries all:(NSMutableArray<Track *> *)all seen:(NSMutableSet<NSString *> *)seen
         progress:(BOOL (^)(NSInteger, NSInteger))progress done:(void (^)(NSArray<Track *> *, NSString *))done {
  NSString *q = [NSString stringWithFormat:@"%@/Users/%@/Items?IncludeItemTypes=Audio&Recursive=true&SortBy=Album,SortName&Fields=DateCreated&StartIndex=%ld&Limit=%ld&api_key=%@",
                 _server, _uid, (long)start, (long)kPageSize, _token];
  NSURLRequest *req = [NSURLRequest requestWithURL:[NSURL URLWithString:q] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:60];
  [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
    NSInteger code = [resp isKindOfClass:NSHTTPURLResponse.class] ? [(NSHTTPURLResponse *)resp statusCode] : 0;
    NSDictionary *j = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    if (code == 401) {
      dispatch_async(dispatch_get_main_queue(), ^{
        self->_token = nil; [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"jf_token"];
        done(nil, @"Session expired. Sign in to Jellyfin again in Settings.");
      });
      return;
    }
    if (![j isKindOfClass:NSDictionary.class] || code / 100 != 2) {
      if (retries > 0) { [self fetchPage:start retries:retries - 1 all:all seen:seen progress:progress done:done]; return; }
      NSString *msg = err ? err.localizedDescription : (code ? [NSString stringWithFormat:@"Server error (%ld)", (long)code] : @"Couldn't reach the server");
      dispatch_async(dispatch_get_main_queue(), ^{ done(nil, msg); });
      return;
    }
    NSArray *items = [j[@"Items"] isKindOfClass:NSArray.class] ? j[@"Items"] : @[];
    for (NSDictionary *i in items) {
      NSString *iid = i[@"Id"];
      if (!iid || [seen containsObject:iid]) continue; // paging by offset can repeat a row if the server's sort has ties
      [seen addObject:iid]; [all addObject:[self trackFromItem:i]];
    }
    NSInteger total = [j[@"TotalRecordCount"] integerValue], next = start + (NSInteger)items.count, loaded = (NSInteger)all.count;
    BOOL last = items.count == 0 || (total > 0 && next >= total); // advance by what the server actually returned, in case it caps page size
    dispatch_async(dispatch_get_main_queue(), ^{
      if (last) { done(all, nil); return; }
      if (progress && !progress(loaded, total)) return; // caller abandoned this load
      [self fetchPage:next retries:kPageRetries all:all seen:seen progress:progress done:done];
    });
  }] resume];
}

#pragma mark - Saved copy of the library list

// One compact row per song: id, title, artist, album, album artist, disc, number, duration, cover id, format, album key, date added, year.
- (Track *)trackFromRow:(NSArray *)r {
  Track *t = [Track new];
  t.itemId = r[0]; t.uid = [@"jf:" stringByAppendingString:t.itemId];
  t.title = r[1]; t.artist = r[2]; t.album = r[3]; t.albumArtist = r[4];
  t.disc = [r[5] integerValue]; t.number = [r[6] integerValue]; t.duration = [r[7] doubleValue];
  NSString *art = r[8]; t.artId = art.length ? art : nil; t.artURL = [self artURLForId:t.artId];
  NSString *q = r[9]; t.quality = q.length ? q : nil;
  t.key = r[10];
  if (r.count >= 13) { t.added = [r[11] doubleValue]; t.year = [r[12] integerValue]; } // lists saved by older versions don't have these
  t.url = [self streamURLFor:t];
  return t;
}

- (void)loadCachedTracks:(void (^)(NSArray<Track *> *))done {
  NSString *server = _server, *user = _uid;
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
    NSArray *out = nil;
    NSData *d = [NSData dataWithContentsOfFile:LibraryCachePath()];
    NSDictionary *j = d ? [NSJSONSerialization JSONObjectWithData:d options:0 error:nil] : nil;
    // A list saved for another server or account is ignored.
    if ([j isKindOfClass:NSDictionary.class] && server.length && [j[@"server"] isEqual:server] && [j[@"user"] isEqual:user] && [j[@"rows"] isKindOfClass:NSArray.class]) {
      NSArray *rows = j[@"rows"]; NSMutableArray *a = [NSMutableArray arrayWithCapacity:rows.count];
      for (NSArray *r in rows) {
        if (![r isKindOfClass:NSArray.class] || r.count < 11 || ![r[0] isKindOfClass:NSString.class] || ![r[10] isKindOfClass:NSString.class]) continue;
        [a addObject:[self trackFromRow:r]];
      }
      out = a;
    }
    dispatch_async(dispatch_get_main_queue(), ^{ done(out ?: @[]); });
  });
}

- (void)saveCachedTracks:(NSArray<Track *> *)tracks {
  NSString *server = _server ?: @"", *user = _uid ?: @"";
  // The rows are copied on the main thread right now (before anything re-keys the tracks); only the file writing is in the background.
  NSMutableArray *rows = [NSMutableArray arrayWithCapacity:tracks.count];
  for (Track *t in tracks) {
    if (!t.itemId.length) continue;
    [rows addObject:@[t.itemId, t.title ?: @"", t.artist ?: @"", t.album ?: @"", t.albumArtist ?: @"", @(t.disc), @(t.number), @(t.duration),
                      t.artId ?: @"", t.quality ?: @"", t.key ?: @"", @(t.added), @(t.year)]];
  }
  dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
    NSData *d = [NSJSONSerialization dataWithJSONObject:@{@"server": server, @"user": user, @"rows": rows} options:0 error:nil];
    [d writeToFile:LibraryCachePath() atomically:YES];
  });
}

- (void)clearCachedTracks { [[NSFileManager defaultManager] removeItemAtPath:LibraryCachePath() error:nil]; }

#pragma mark - Details + lyrics

- (void)describe:(Track *)t done:(void (^)(void))done {
  if (!t.itemId.length || t.qualityFinal || !self.loggedIn) return;
  NSString *q = [NSString stringWithFormat:@"%@/Users/%@/Items?Ids=%@&Fields=MediaSources&api_key=%@", _server, _uid, t.itemId, _token];
  [[[NSURLSession sharedSession] dataTaskWithURL:[NSURL URLWithString:q] completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
    NSDictionary *j = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    NSArray *items = ([j isKindOfClass:NSDictionary.class] && [j[@"Items"] isKindOfClass:NSArray.class]) ? j[@"Items"] : nil;
    NSDictionary *item = [items.firstObject isKindOfClass:NSDictionary.class] ? items.firstObject : nil;
    NSArray *sources = [item[@"MediaSources"] isKindOfClass:NSArray.class] ? item[@"MediaSources"] : nil;
    NSDictionary *src = [sources.firstObject isKindOfClass:NSDictionary.class] ? sources.firstObject : nil;
    NSArray *streams = [src[@"MediaStreams"] isKindOfClass:NSArray.class] ? src[@"MediaStreams"] : @[];
    NSDictionary *audio = nil;
    for (NSDictionary *s in streams) if ([s isKindOfClass:NSDictionary.class] && [s[@"Type"] isEqual:@"Audio"]) { audio = s; break; }
    NSString *label = audio ? QualityLabel(audio, [src[@"Container"] isKindOfClass:NSString.class] ? src[@"Container"] : nil) : nil;
    if (!label) return;
    dispatch_async(dispatch_get_main_queue(), ^{ t.quality = label; t.qualityFinal = YES; if (done) done(); });
  }] resume];
}

#pragma mark - Playlists on the server (for importing)

- (void)getJSON:(NSString *)url done:(void (^)(NSDictionary *j, NSString *err))done {
  NSURLRequest *req = [NSURLRequest requestWithURL:[NSURL URLWithString:url] cachePolicy:NSURLRequestReloadIgnoringLocalCacheData timeoutInterval:30];
  [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
    NSInteger code = [resp isKindOfClass:NSHTTPURLResponse.class] ? [(NSHTTPURLResponse *)resp statusCode] : 0;
    id j = (data && code / 100 == 2) ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    NSString *msg = nil;
    if (![j isKindOfClass:NSDictionary.class]) msg = err ? err.localizedDescription : (code == 401 ? @"Session expired. Sign in to Jellyfin again in Settings." : (code ? [NSString stringWithFormat:@"Server error (%ld)", (long)code] : @"Couldn't reach the server"));
    dispatch_async(dispatch_get_main_queue(), ^{ done(msg ? nil : j, msg); });
  }] resume];
}

- (void)fetchPlaylists:(void (^)(NSArray<NSDictionary *> *, NSString *))done {
  if (!self.loggedIn) { done(nil, @"Not signed in to Jellyfin."); return; }
  NSString *q = [NSString stringWithFormat:@"%@/Users/%@/Items?IncludeItemTypes=Playlist&Recursive=true&SortBy=SortName&Fields=ChildCount&api_key=%@", _server, _uid, _token];
  [self getJSON:q done:^(NSDictionary *j, NSString *err) {
    if (err) { done(nil, err); return; }
    NSMutableArray *out = [NSMutableArray array];
    for (NSDictionary *i in ([j[@"Items"] isKindOfClass:NSArray.class] ? j[@"Items"] : @[])) {
      if (![i isKindOfClass:NSDictionary.class] || ![i[@"Id"] isKindOfClass:NSString.class]) continue;
      NSString *mt = [i[@"MediaType"] isKindOfClass:NSString.class] ? i[@"MediaType"] : nil;
      if (mt.length && ![mt isEqual:@"Audio"]) continue; // skip video playlists
      NSInteger n = [i[@"ChildCount"] integerValue];
      [out addObject:@{@"id": i[@"Id"], @"name": [i[@"Name"] isKindOfClass:NSString.class] ? i[@"Name"] : @"Playlist",
                       @"sub": n > 0 ? [NSString stringWithFormat:@"%@ %@", FormatCount(n), n == 1 ? @"song" : @"songs"] : @"Playlist"}];
    }
    done(out, nil);
  }];
}

- (void)fetchPlaylistItems:(NSString *)playlistId done:(void (^)(NSArray<NSDictionary *> *, NSString *))done {
  if (!self.loggedIn || !playlistId.length) { done(nil, @"Not signed in to Jellyfin."); return; }
  NSString *q = [NSString stringWithFormat:@"%@/Playlists/%@/Items?UserId=%@&Limit=20000&api_key=%@", _server, playlistId, _uid, _token];
  [self getJSON:q done:^(NSDictionary *j, NSString *err) {
    if (err) { done(nil, err); return; }
    NSMutableArray *out = [NSMutableArray array];
    for (NSDictionary *i in ([j[@"Items"] isKindOfClass:NSArray.class] ? j[@"Items"] : @[])) {
      if (![i isKindOfClass:NSDictionary.class] || ![i[@"Id"] isKindOfClass:NSString.class]) continue;
      NSString *artist = [i[@"Artists"] isKindOfClass:NSArray.class] ? [i[@"Artists"] firstObject] : nil;
      [out addObject:@{@"uid": [@"jf:" stringByAppendingString:i[@"Id"]], @"title": i[@"Name"] ?: @"", @"artist": artist ?: @"",
                       @"album": i[@"Album"] ?: @"", @"dur": @([i[@"RunTimeTicks"] doubleValue] / 1e7)}];
    }
    done(out, nil);
  }];
}

// Jellyfin 10.9+ serves lyrics at /Audio/{id}/Lyrics as {"Lyrics":[{"Text":"...","Start":ticks}, ...]}. Older servers answer 404.
- (void)lyricsFor:(Track *)t done:(void (^)(NSArray<NSDictionary *> *))done {
  if (!t.itemId.length || !self.loggedIn) { done(nil); return; }
  NSString *q = [NSString stringWithFormat:@"%@/Audio/%@/Lyrics?api_key=%@", _server, t.itemId, _token];
  NSURLRequest *req = [NSURLRequest requestWithURL:[NSURL URLWithString:q] cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:15];
  [[[NSURLSession sharedSession] dataTaskWithRequest:req completionHandler:^(NSData *data, NSURLResponse *resp, NSError *err) {
    NSInteger code = [resp isKindOfClass:NSHTTPURLResponse.class] ? [(NSHTTPURLResponse *)resp statusCode] : 0;
    NSDictionary *j = (data && code / 100 == 2) ? [NSJSONSerialization JSONObjectWithData:data options:0 error:nil] : nil;
    NSArray *lines = ([j isKindOfClass:NSDictionary.class] && [j[@"Lyrics"] isKindOfClass:NSArray.class]) ? j[@"Lyrics"] : nil;
    dispatch_async(dispatch_get_main_queue(), ^{ done(lines.count ? lines : nil); });
  }] resume];
}
@end
