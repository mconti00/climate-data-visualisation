# This line indicates that the script should be executed using the Korn shell (ksh), where path /bin/ksh specifies where the ksh interpreter is in system.
# Script is named compose_contour_plots.ksh, then you can run it simply by typing compose_contour_plots.ksh, instead of " ksh compose_contour_plots.ksh".
#!/bin/ksh
NCL_SCRIPT="./t_plotting.ncl"   #-- name of the NCL script to be created (see below)
IFILE="../../datasets/ERA5_history/data_stream-oper_stepType-instant.nc"  #-- data input file
OUTPUT_DIR="../../output_plots"  # Specify output directory here  

RUN_NCL=1   #-- flag to determine whether NCL script below will eventually be executed or skipped (1: NCL commands shouold be ran; 0: dhould be skipped)
RUN_COMPOSE=1   #-- run/skip ImageMagick distort/composite (1: do it; 0: skip)

#***********************************************
#-------------------------------
#-- write NCL script
#-------------------------------
#  In Unix/Linux "cat" used to concatenate and display the contents of files. It can also be used to create new files or append content to existing files.
# The "EOF" indicates the beginning of a here-document.
# cat << EOF > ${NCL_SCRIPT}
# begin
# ...
# end
# EOF
# End of a here-document 

#-- NCL script already exists in this case:
# Execute the existing NCL script (you can run the file without having to call NCL because of the shebang #!/usr/bin/env ncl located in .ncl file)
ncl ${NCL_SCRIPT}

# Check if the NCL script ran successfully
if [ $? -eq 0 ]; then
    echo "NCL script executed successfully."
else
    echo "NCL script encountered an error."
fi


#***********************************************
#-------------------------------------------------------------------
#-- First, run NCL scripts to generate the input images
#-------------------------------------------------------------------
if [[ $RUN_NCL == 1 ]] ; then
    echo "--------------------------------------------"
    echo "** run NCL"
    echo "--------------------------------------------"

    ncl -Q -n ${NCL_SCRIPT} #-- "ncl" invoking NCAR cmd language interpreter; 
                            # -Q = "quiet mode" (run NCL without standard output)
fi # end of "if" block


#-------------------------------------------------------------------
#-- Tilt of the plot and create the composed plot
#-------------------------------------------------------------------
if [[ $RUN_COMPOSE == 1 ]] ; then
    echo "--------------------------------------------"
    echo "** run ImageMagick"
    echo "--------------------------------------------"

    rm -rf ${OUTPUT_DIR}/t_composed.jpg #-- delete old composed file

    #-- new width and height of sheared images 1685x2383
    co1="${OUTPUT_DIR}/scratch/t_world_map.000001.png"
    co2="${OUTPUT_DIR}/scratch/t_world_map.000002.png"
    co3="${OUTPUT_DIR}/scratch/t_world_map.000003.png"

    co_width=2000 ; co_height=600
    dxco1=25 ; dxco2=25 ; dxco3=1
    dyco1=1370 ; dyco2=890 ; dyco3=400
    angle=-40

    #-- labelbar horizontal
    lb="${OUTPUT_DIR}/scratch/plot_labelbar.png"
    lb_width=1335 ; lb_height=80
    dxlb=225 ; dylb=2050

    #-- title string
    ti="${OUTPUT_DIR}/scratch/plot_title.png"
    ti_width=1500 ; ti_height=60
    dxti=90 ; dyti=180

    # Set new width and height for images
    co_width=2000
    co_height=600

    echo " - cut off white space around the plot "
    alpha=on
    bgc=white

    convert -alpha $alpha -background $bgc -density 300 -trim $co1 -repage +0+0 tmp_c1.png 
    convert -alpha $alpha -background $bgc -density 300 -trim $co2 -repage +0+0 tmp_c2.png
    convert -alpha $alpha -background $bgc -density 300 -trim $co3 -repage +0+0 tmp_c3.png
    convert -alpha $alpha -background $bgc -density 300 -trim $ti -repage +0+0 tmp_t.png
    convert -alpha $alpha -background $bgc -density 300 -trim $lb -repage +0+0 tmp_l.png

    echo " - crop white space done"

    #-- original and new coordinate positions of the edges for distortion
    xul=0 ; dxul=400
    yul=0 ; dyul=50

    xur=2200 ; dxur=1500
    yur=0 ; dyur=50

    xlr=2200 ; dxlr=1900
    ylr=1200 ; dylr=1200

    xll=0 ; dxll=0
    yll=1200 ; dyll=1200

    #-- do the distortion and write the result to a temporary file
    # "convert" requires imagemagick to be installed!!!
    convert tmp_c1.png -alpha $alpha -virtual-pixel transparent \
            -distort Perspective "$xul,$yul $dxul,$dyul \
            $xur,$yur $dxur,$dyur \
            $xlr,$ylr $dxlr,$dylr \
            $xll,$yll $dxll,$dyll" tmp_contour_1.png

    #-- do the distortion and write the result to a temporary file
    convert tmp_c2.png -alpha $alpha -virtual-pixel transparent \
            -distort Perspective "$xul,$yul $dxul,$dyul \
            $xur,$yur $dxur,$dyur \
            $xlr,$ylr $dxlr,$dylr \
            $xll,$yll $dxll,$dyll" tmp_contour_2.png

    #-- do the distortion and write the result to a temporary file
    convert tmp_c3.png -alpha $alpha -virtual-pixel transparent \
            -distort Perspective "$xul,$yul $dxul,$dyul \
            $xur,$yur $dxur,$dyur \
            $xlr,$ylr $dxlr,$dylr \
            $xll,$yll $dxll,$dyll" tmp_contour_3.png

    echo " - distortion done"

    #-- compose all images a one new image of size (16:9 1688x3000)
    font=Courier-Bold

    convert -size 1685x2383 xc: \
        \( tmp_contour_3.png -font $font -pointsize 42 -draw "text 10,500 '1000hPa'" -resize ${co_width}x${co_height}! \) \
        -geometry +${dxco1}+${dyco1} -composite \
        \( tmp_contour_2.png -font $font -pointsize 42 -draw "text 10,500 '850hPa'" -resize ${co_width}x${co_height}! \) \
        -geometry +${dxco2}+${dyco2} -composite \
        \( tmp_contour_1.png -font $font -pointsize 42 -draw "text 35,500 '300hPa'" -resize ${co_width}x${co_height}! \) \
        -geometry +${dxco3}+${dyco3} -composite \
        \( tmp_l.png -resize ${lb_width}x${lb_height}! \) -geometry +${dxlb}+${dylb} -composite \
        \( tmp_t.png -resize ${ti_width}x${ti_height}! \) -geometry +${dxti}+${dyti} -composite \
        tmp_compose.jpg


    echo " - composition done"

    #-- resize image to standard A3 842x1188(1920x1080) pixel size
    convert -resize 842x1188 tmp_compose.jpg ${OUTPUT_DIR}/t_composed.jpg

    #-- clean up
    rm -rf ${OUTPUT_DIR}/scratch/plot_labelbar.png
    rm -rf ${OUTPUT_DIR}/scratch/plot_title.png
    rm -rf ${OUTPUT_DIR}/scratch/t_world_map.00000{1..3}.png
    rm -rf tmp_*.png tmp_*.jpg
    # mv -n ${OUTPUT_DIR}/o3_world_map.00000{1..3}.png ${OUTPUT_DIR}/scratch/
fi

echo "--------------------------------------------"
#-------------------------------------------------------------------
exit