"""Pixel-art icons for the pixel themes (Windows 95, Winamp, Game Boy, Commodore 64, Terminal): every icon on a 16 x 16 grid,
same numbers as make_icons.py. Run: python make_pixel_icons.py preview.png  -> a zoomed preview, plus table.txt with the
`case k: return "...";` lines for PixelArt() in UI.m. Later definitions of an icon replace earlier ones."""
import math, sys
from PIL import Image, ImageDraw
N=16
def blank(): return [[0]*N for _ in range(N)]
def put(g,x,y,v=1):
    if 0<=x<N and 0<=y<N: g[y][x]=v
def each(g,f,v=1):
    for y in range(N):
        for x in range(N):
            if f(x+.5,y+.5): g[y][x]=v
def segd(px,py,a,b):
    ax,ay=a;bx,by=b;dx,dy=bx-ax,by-ay;L=dx*dx+dy*dy
    t=0 if L==0 else max(0,min(1,((px-ax)*dx+(py-ay)*dy)/L))
    return math.hypot(px-ax-t*dx,py-ay-t*dy)
def line(g,a,b,t=1.0,v=1): each(g,lambda x,y:segd(x,y,a,b)<=t/2+1e-9,v)
def pline(g,pts,t=1.0,v=1):
    for i in range(len(pts)-1): line(g,pts[i],pts[i+1],t,v)
def rect(g,x0,y0,x1,y1,v=1):   # filled, inclusive pixel coords
    for y in range(y0,y1+1):
        for x in range(x0,x1+1): put(g,x,y,v)
def box(g,x0,y0,x1,y1,v=1):
    for x in range(x0,x1+1): put(g,x,y0,v); put(g,x,y1,v)
    for y in range(y0,y1+1): put(g,x0,y,v); put(g,x1,y,v)
def disc(g,cx,cy,r,v=1,ry=None):
    ry=ry or r; each(g,lambda x,y:((x-cx)/r)**2+((y-cy)/ry)**2<=1.0001,v)
def ring(g,cx,cy,r,t=1.0,v=1): each(g,lambda x,y:abs(math.hypot(x-cx,y-cy)-r)<=t/2,v)
def inside(px,py,pts):
    c=False;n=len(pts)
    for i in range(n):
        x1,y1=pts[i];x2,y2=pts[(i+1)%n]
        if (y1>py)!=(y2>py) and px<(x2-x1)*(py-y1)/(y2-y1)+x1: c=not c
    return c
def poly(g,pts,v=1): each(g,lambda x,y:inside(x,y,pts),v)
def art(rows):
    g=blank()
    for y,r in enumerate(rows):
        for x,ch in enumerate(r):
            if ch=='#': put(g,x,y)
    return g

I={}
g=blank(); box(g,1,3,14,14); rect(g,3,1,12,1); ring(g,8,9,3.2,1.1); rect(g,7,8,8,9); I[0]=g          # albums
g=blank(); disc(g,8,4.8,3.3); each(g,lambda x,y:y>9 and ((x-8)/6.6)**2+((y-15.2)/5.6)**2<=1); I[1]=g   # artists
g=blank(); rect(g,9,2,9,11); disc(g,6.6,12.2,3,ry=2.3); pline(g,[(9.5,2.5),(11,3.5),(12.5,5),(12.5,7.5)],1.1); I[2]=g  # songs
g=blank(); ring(g,6.6,6.6,4.6,1.6); line(g,(10.2,10.2),(14.2,14.2),2.2); I[3]=g                       # search
g=blank(); pline(g,[(2,5.5),(8,11.5),(14,5.5)],2.2); I[4]=g                                           # close
g=blank(); poly(g,[(4,1.5),(14,8),(4,14.5)]); I[5]=g                                                  # play
g=blank(); rect(g,3,2,6,13); rect(g,9,2,12,13); I[6]=g                                                # pause
g=blank(); poly(g,[(1,3.5),(8,8),(1,12.5)]); poly(g,[(8,3.5),(15,8),(8,12.5)]); I[7]=g                # next
g=blank(); poly(g,[(15,3.5),(8,8),(15,12.5)]); poly(g,[(8,3.5),(1,8),(8,12.5)]); I[8]=g               # previous
g=blank(); rect(g,1,2,14,3); rect(g,1,6,14,7); rect(g,1,10,7,11); rect(g,12,9,12,14); disc(g,10.4,13.8,2.1,ry=1.6); rect(g,13,9,14,10); I[9]=g  # playlists
g=blank(); box(g,1,2,14,10); rect(g,2,2,13,2,0); rect(g,2,1,13,1); put(g,1,2,0); put(g,14,2,0); put(g,1,10,0); put(g,14,10,0); rect(g,2,11,13,11); rect(g,2,10,13,10,0)
g=blank()
g=art(["................",
       "..############..",
       ".#............#.",
       ".#............#.",
       ".#..########..#.",
       ".#............#.",
       ".#..#####.....#.",
       ".#............#.",
       ".#............#.",
       "..###.########..",
       "....#.#.........",
       "....##..........",
       "....#...........",
       "................",
       "................",
       "................"]); I[10]=g                                                                  # lyrics
g=blank(); rect(g,1,2,14,3); rect(g,1,6,9,7); rect(g,1,10,6,11); rect(g,9,11,15,12); rect(g,11,9,12,14); I[11]=g  # add to playlist
g=blank(); rect(g,1,7,3,9); rect(g,7,7,9,9); rect(g,13,7,15,9)
g=blank(); rect(g,1,7,3,9); rect(g,6,7,8,9); rect(g,11,7,13,9)
g=blank(); rect(g,2,7,4,9); rect(g,7,7,9,9); rect(g,12,7,14,9); I[12]=g                              # more
g=blank(); ring(g,8,8,6.6,1.2); rect(g,7,4,8,10); pline(g,[(4.5,8),(8,11.5),(11.5,8)],1.6); I[13]=g     # download
g=blank(); rect(g,2,9,4,14); rect(g,7,3,9,14); rect(g,12,6,14,14); I[14]=g                           # stats
g=blank(); disc(g,8,8,5.2)
for i in range(8):
    a=i*math.pi/4; cx=8+6.3*math.cos(a); cy=8+6.3*math.sin(a); disc(g,cx,cy,1.5)
disc(g,8,8,2.2,0); I[15]=g                                                                             # settings
g=blank(); pline(g,[(5,3.5),(1.5,8),(5,12.5)],1.6); pline(g,[(11,3.5),(14.5,8),(11,12.5)],1.6); line(g,(9.6,2),(6.4,14),1.4); I[16]=g  # code
g=blank(); ring(g,8,8,6.6,1.2); each(g,lambda x,y:abs(math.hypot((x-8)/2.9,(y-8)/6.6)-1)<=.13); rect(g,2,7,13,7); I[17]=g   # website
g=blank(); poly(g,[(1,1.5),(5.5,4),(1,6.5)]); rect(g,7,3,14,4); rect(g,1,8,14,9); rect(g,1,12,14,13); I[18]=g   # up next
g=blank(); disc(g,7.5,8.5,6.3); disc(g,11.5,4.5,5.2,0); I[19]=g                                       # sleep
HOUSE=[(8,1),(15,7.6),(13,7.6),(13,14.5),(3,14.5),(3,7.6),(1,7.6)]
g=blank(); pline(g,[(1.5,7.5),(8,1.5),(14.5,7.5)],1.3); rect(g,3,7,3,14); rect(g,12,7,12,14); rect(g,3,14,12,14); rect(g,7,10,8,13); I[20]=g   # home
g=art(["................",
       "...........#....",
       "...........##...",
       ".###....#######.",
       "....#..#...##...",
       ".....##....#....",
       ".....##.........",
       "....#..#........",
       ".....................",
       "................",
       "................",
       "................",
       "................",
       "................",
       "................",
       "................"])
g=art(["................",
       "............#...",
       "............##..",
       "##.......######.",
       "..#.....#...##..",
       "...#...#....#...",
       "....#.#.........",
       ".....#..........",
       "....#.#.........",
       "...#...#....#...",
       "..#.....#...##..",
       "##.......######.",
       "............##..",
       "............#...",
       "................",
       "................"]); I[21]=g                                                                  # shuffle
g=art(["................",
       "..........#.....",
       "..........##....",
       "..#########.#...",
       ".#........##....",
       ".#........#.....",
       ".#..............",
       ".#............#.",
       "..............#.",
       ".....#........#.",
       "....##........#.",
       "...#.#########..",
       "....##..........",
       ".....#..........",
       "................",
       "................"]); I[22]=g                                                                  # repeat
HEART=["................",
       "..####....####..",
       ".#....#..#....#.",
       "#......##......#",
       "#..............#",
       "#..............#",
       ".#............#.",
       "..#..........#..",
       "...#........#...",
       "....#......#....",
       ".....#....#.....",
       "......#..#......",
       ".......##.......",
       "................",
       "................",
       "................"]
I[23]=art(HEART)
HF=[r.replace('.','x') for r in HEART]
g=art(HEART)
for y in range(N):
    xs=[x for x in range(N) if g[y][x]]
    if len(xs)>=2:
        for x in range(xs[0],xs[-1]+1): g[y][x]=1
g[3][7]=g[3][8]=1
for x in (7,8): g[2][x]=0
I[24]=g
g=blank(); poly(g,[(8,0.8),(15.2,7.8),(13,7.8),(13,15),(3,15),(3,7.8),(0.8,7.8)]); rect(g,7,10,8,14,0); I[30]=g  # home sel
g=blank(); rect(g,3,1,12,1); rect(g,1,3,14,14); disc(g,8,9,3.6,0); rect(g,7,8,8,9); I[31]=g            # albums sel

# shift everything 0 rows: center check
def bbox(g):
    ys=[y for y in range(N) if any(g[y])]; xs=[x for x in range(N) if any(g[y][x] for y in range(N))]
    return (min(xs),min(ys),max(xs),max(ys)) if ys else None
def center(g):
    b=bbox(g); 
    if not b: return g
    x0,y0,x1,y1=b; dx=(15-x1-x0)//2; dy=(15-y1-y0)//2
    o=blank()
    for y in range(N):
        for x in range(N):
            if g[y][x]: put(o,x+dx,y+dy)
    return o
for k in I: I[k]=center(I[k])

def preview(path,z=8):
    ks=sorted(I); cols=9; rows=(len(ks)+cols-1)//cols; cell=N*z+20
    im=Image.new('RGB',(cols*cell+10, rows*cell+10+80),(18,20,24)); d=ImageDraw.Draw(im)
    for i,k in enumerate(ks):
        ox=10+(i%cols)*cell; oy=10+(i//cols)*cell
        for y in range(N):
            for x in range(N):
                if I[k][y][x]: d.rectangle([ox+x*z,oy+y*z,ox+x*z+z-1,oy+y*z+z-1],fill=(140,255,150))
        d.text((ox,oy+N*z+2),str(k),fill=(120,120,120))
    # actual size strip (3px dots = tab icon on a 2x screen)
    oy=rows*cell+20
    for i,k in enumerate(ks):
        ox=10+i*52
        for y in range(N):
            for x in range(N):
                if I[k][y][x]: d.rectangle([ox+x*3,oy+y*3,ox+x*3+2,oy+y*3+2],fill=(140,255,150))
    im.save(path)
if __name__=='__main__':
    preview(sys.argv[1])

I[0]=center(art(["...##########...",
 "................",
 ".##############.",
 ".#............#.",
 ".#....####....#.",
 ".#...#....#...#.",
 ".#..#......#..#.",
 ".#..#..##..#..#.",
 ".#..#..##..#..#.",
 ".#..#......#..#.",
 ".#...#....#...#.",
 ".#....####....#.",
 ".#............#.",
 ".##############.",
 "................",
 "................"]))
I[31]=center(art(["...##########...",
 "................",
 ".##############.",
 ".##############.",
 ".######....####.",
 ".#####......###.",
 ".####........##.",
 ".####...##...##.",
 ".####...##...##.",
 ".####........##.",
 ".#####......###.",
 ".######....####.",
 ".##############.",
 ".##############.",
 "................",
 "................"]))
I[3]=center(art(["................",
 "....#####.......",
 "...#.....#......",
 "..#.......#.....",
 ".#.........#....",
 ".#.........#....",
 ".#.........#....",
 ".#.........#....",
 ".#.........#....",
 "..#.......#.....",
 "...#.....###....",
 "....#####.###...",
 "...........###..",
 "............###.",
 ".............##.",
 "................"]))
I[16]=center(art(["................",
 "..........#.....",
 "....#.....#..#..",
 "...#.....#....#.",
 "..#......#.....#",
 ".#......#......#",
 "#.......#.......",
 ".#.....#.......#",
 "..#....#......#.",
 "...#..#......#..",
 "....#.#.....#...",
 "......#.........",
 "................",
 "................",
 "................",
 "................"]))
I[16]=center(art(["................",
 "...........#....",
 "....#......#.#..",
 "...#......#...#.",
 "..#.......#....#",
 ".#.......#......#",
 "#........#.......",
 ".#......#.......#",
 "..#.....#......#.",
 "...#...#......#..",
 "....#..#.....#...",
 ".......#.........",
 "................",
 "................",
 "................",
 "................"]))
g=blank(); pline(g,[(5.5,3.5),(1.5,8),(5.5,12.5)],1.15); pline(g,[(10.5,3.5),(14.5,8),(10.5,12.5)],1.15); line(g,(9.3,2.2),(6.7,13.8),1.05); I[16]=center(g)
I[17]=center(art(["................",
 ".....######.....",
 "...##..##..##...",
 "..#...#..#...#..",
 ".#...#....#...#.",
 ".#...#....#...#.",
 "#...#......#...#",
 "################",
 "#...#......#...#",
 ".#...#....#...#.",
 ".#...#....#...#.",
 "..#...#..#...#..",
 "...##..##..##...",
 ".....######.....",
 "................",
 "................"]))
HF=art(HEART)
for y in range(N):
    xs=[x for x in range(N) if HF[y][x]]
    if len(xs)>=2:
        for x in range(xs[0],xs[-1]+1): HF[y][x]=1
I[24]=center(HF)
g=blank(); pline(g,[(2.5,5.5),(8,11),(13.5,5.5)],1.7); I[4]=center(g)
preview('preview.png')
I[24]=center(art(["................",
 "..####....####..",
 ".######..######.",
 "################",
 "################",
 "################",
 ".##############.",
 "..############..",
 "...##########...",
 "....########....",
 ".....######.....",
 "......####......",
 ".......##.......",
 "................",
 "................",
 "................"]))
preview('preview.png')
# ObjC table: one string of 256 chars per icon
def objc():
    out=[]
    for k in sorted(I):
        s=''.join(''.join('#' if v else '.' for v in row) for row in I[k])
        out.append('    case %d: return "%s";' % (k,s))
    return '\n'.join(out)
open('table.txt','w').write(objc())
