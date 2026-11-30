#!/bin/sh
# Nine seconds before the deadline — the video for the make.fun bounty
# post-x-nine-seconds-before-the-20261129-0600.
#
# The clip: the last ten seconds before a contest closes. A countdown from 10,
# with entries landing and the leaderboard settling, then LOCKED. The last 2.5
# seconds carry make.fun's referral end card (16:9, from the press pack) with
# our own referral code typed into its field, exactly as the press kit guide
# shows (card over the last 2.5 s, clip blurred sigma 28 and desaturated,
# fading in over 0.8 s, code in JetBrains Mono Bold, ink #191419).
#
# Run: sh build_video.sh   (writes clip.mp4, then nine-seconds.mp4)
set -e
cd "$(dirname "$0")"

CARD=card-16x9.webm
FONT_CODE=JetBrainsMono-Bold.ttf
FONT_MAIN=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf
CODE=a3fzvgn9
W=1920
H=1080
LEN=2.5
REST=1.433
CX=432
CY=694
CW=5
CH=77
MID=733
SIZE=62
HOLD=0

# 1) The countdown clip: 10 seconds, 30 fps, 1920x1080.
ffmpeg -y -v error \
  -f lavfi -i "color=c=0x14101a:s=${W}x${H}:d=10:r=30" \
  -vf "drawtext=fontfile=$FONT_MAIN:text='THE LAST TEN SECONDS':fontsize=64:fontcolor=white:x=(w-text_w)/2:y=90,drawtext=fontfile=$FONT_MAIN:text='make.fun - entries landing, leaderboard locking':fontsize=36:fontcolor=0xE8E0EC:x=(w-text_w)/2:y=180,drawtext=fontfile=$FONT_MAIN:text='%{eif\:10-floor(t)\:d}':fontsize=420:fontcolor=0xc41c83:x=(w-text_w)/2:y=290,drawtext=fontfile=$FONT_MAIN:text='entries are landing...':fontsize=44:fontcolor=white:x=(w-text_w)/2:y=830:enable='lt(t,2.5)',drawtext=fontfile=$FONT_MAIN:text='the leaderboard is settling...':fontsize=44:fontcolor=white:x=(w-text_w)/2:y=830:enable='gte(t,2.5)*lt(t,5)',drawtext=fontfile=$FONT_MAIN:text='one last entry slips in - \$100 on the line':fontsize=44:fontcolor=white:x=(w-text_w)/2:y=830:enable='gte(t,5)*lt(t,7.5)',drawtext=fontfile=$FONT_MAIN:text='LOCKED':fontsize=120:fontcolor=white:x=(w-text_w)/2:y=780:enable='gte(t,7.5)',drawbox=x=0:y=1040:w='1920*(10-t)/10':h=40:color=0xc41c83:t=fill" \
  -c:v libx264 -pix_fmt yuv420p -crf 18 clip.mp4

# 2) Lay the referral end card over the last 2.5 seconds, code typed in.
D=$(ffprobe -v error -show_entries format=duration -of csv=p=0 clip.mp4)
T=$(awk "BEGIN{print $D+$HOLD-$LEN}")
ffmpeg -y -v error -i clip.mp4 -c:v libvpx-vp9 -i "$CARD" -filter_complex "
[0:v]scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,setsar=1,fps=60,tpad=stop_mode=clone:stop_duration=$HOLD,format=yuva420p,split[clip][soft];
[soft]gblur=sigma=28,eq=saturation=0.35,fade=t=in:st=$T:d=0.8:alpha=1[soft];
[clip][soft]overlay[bg];
[1:v]format=yuva420p,setpts=PTS-STARTPTS+$T/TB[card];
[bg][card]overlay=eof_action=pass,
drawbox=x=$CX-2:y=$CY-2:w=$CW+4:h=$CH+4:color=white:t=fill:enable='gte(t,$T+$REST)',
drawtext=fontfile=$FONT_CODE:text=$CODE:fontsize=$SIZE:fontcolor=0x191419:x=$CX:y=$MID-(ascent-descent)/2:enable='gte(t,$T+$REST)'[v]" \
  -map '[v]' -map '0:a?' -c:v libx264 -pix_fmt yuv420p -crf 18 -c:a aac -movflags +faststart nine-seconds.mp4

echo "wrote nine-seconds.mp4"
ffprobe -v error -show_entries format=duration,size -show_entries stream=width,height,r_frame_rate,codec_name -of default=noprint_wrappers=1 nine-seconds.mp4
