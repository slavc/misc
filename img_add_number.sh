#!/bin/bash
#
# Add a sequence number of the form '(n)' to the bottom right of the images
# sepcified on the command line.
#
# Usage example:
#   img_add_number.sh image1.jpg image2.jpg ...
#

FONT=arial

i=1
for f in "$@"; do
	out_f="out_$i.${f##*.}"
	caption="($i)"
	i=$(($i+1))
	pointsize=$(identify -format "%[fx:int(w*0.05)]" "$f")
	off_wh=$(bc<<<"scale=0; $pointsize*0.1")
	off_bk=$(bc<<<"scale=0; $off_wh*0.6")
	convert -auto-orient \
		-gravity SouthEast \
		-pointsize $pointsize \
		-font arial \
		-draw "fill black text "$off_bk,$off_bk" '"$caption"' fill white text "$off_wh,$off_wh" '"$caption"'" \
		"$f" \
		"$out_f"
done
