title = "NCL contour plots overlayed by ImageMagisk"

dir = "/mnt/c/Users/conti/climdata_processing/datasets/NCL_user_guide/"
filename = "rectilinear_grid_3D.nc"
filepath = dir + filename

; We reaad the file
f = addfile("/mnt/c/Users/conti/climdata_processing/datasets/NCL_user_guide/rectilinear_grid_3D.nc","r")
print(f)

; Defining/reading variable t:
t = f->t
; print(t)

;-- lev = 100000, 92500, 85000, 77500, 70000, 60000, 50000, 40000, 30000, 25000,
;-- 20000, 15000, 10000, 7000, 5000, 3000, 1000 ;

; Defining an array of three numbers: 0, 2, 8:
slev = (/0,2,8/) 

;-- contour plot workstation
wks_type = "png"
wks_type@wkWidth = 2500
wks_type@wkHeight = 2500
wks_type@wkForegroundColor = "black"
wks_type@wkBackgroundOpacityF = 0.0
wks = gsn_open_wks(wks_type, "plot_contour")

;-- title plot workstation
wkst_type = "png"
wkst_type@wkWidth = 2500
wkst_type@wkHeight = 2500
wkst = gsn_open_wks(wkst_type, "plot_title")

;-- labelbar plot workstation
wksl_type = "png"
wksl_type@wkWidth = 2500
wksl_type@wkHeight = 2500
wksl = gsn_open_wks(wksl_type, "plot_labelbar")

;-- Create a colour palette
;-- read color map and make the colors slightly transparent
cmap = read_colormap_file("BlueYellowRed") ;-- read RGBA colormap
cmap(:,3) = 0.8 ;-- 0: full transparent, 1: full opaque


;-------------------------------
;-- Contour plot:
;-------------------------------
; Initialising a resource variable to create a resource list that will hold various plotting configurations
res = True
res@gsnLeftString = "" ;-- setting no text (empty "") displayed on the left side of the contour plot 
res@gsnRightString = "" ;-- no right string

res@cnFillOn = True ;-- enables filling of contours in the plot
res@cnFillPalette = cmap ;-- set the defined color map (palette) used for filling the contours
res@cnLinesOn = False ;-- disable drawing of contour lines
res@cnLineLabelsOn = False ;-- disables labels of contour line
res@cnInfoLabelOn = False ;-- turns off contour info label
res@cnMissingValFillColor = "wheat4" ;-- specifies the fills colour as "wheat4" for missing values in data
res@cnMissingValFillPattern = 0 ;-- a value of "0" means that missing values will be represented with a solid fill

res@cnLevelSelectionMode = "ManualLevels" ;-- use manual contour line levels (to define min and man contour values and spacing)
res@cnMinLevelValF = 230.0 ;-- contour min. value
res@cnMaxLevelValF = 320.0 ;-- contour max. value
res@cnLevelSpacingF = 5.0 ;-- contour interval

res@tmXTOn = True ;-- turn on tickmarks at top axis
res@tmXTLabelsOn = True ;-- draw tickmark labels
res@tmXTMajorLineColor = "black" ;-- choose top x-axis color
res@tmXTLabelFontColor = "black" ;-- choose top x-axis label color
res@tmXUseBottom = False ;-- do not use bottom x-axis
res@tmXBOn = False ;-- turn off tickmarks at bottom axis
res@tmYLOn = True ;-- turn on tickmarks at left axis

res@tmYLLabelsOn = True ;-- draw tickmark labels
res@tmYLMajorLineColor = "black" ;-- choose left y-axis color
res@tmYLLabelFontColor = "black" ;-- choose left y-axis label color
res@tmYUseLeft = True ;-- use left y-axis

res@mpGeophysicalLineThicknessF = 4.0 ;-- increase coastal outlines thicker
res@mpFillOn = False ;-- do not fill land areas

res@lbLabelBarOn = False ;-- don't draw labelbar

res@tmXTOn = False ;-- turn on/off tickmarks at top axis
res@tmYLOn = False ;-- turn on/off tickmarks at top axis

contour = gsn_csm_contour_map(wks,t(0,slev(2),:,:),res) ;-- create plot; advance contour frame
print(" - contour plot done: level = "+sprinti("%4i",toint(f->lev(slev(2))/100))+" hPa")
contour = gsn_csm_contour_map(wks,t(0,slev(1),:,:),res) ;-- create plot; advance contour frame
print(" - contour plot done: level = "+sprinti("%4i",toint(f->lev(slev(1))/100))+" hPa")
contour = gsn_csm_contour_map(wks,t(0,slev(0),:,:),res) ;-- create plot; advance contour frame
print(" - contour plot done: level = "+sprinti("%4i",toint(f->lev(slev(0))/100))+" hPa")

;-------------------------------
;-- Title plot:
;-------------------------------
tires = True
tires@txJust = "CenterCenter" ;-- text justification
tires@txFontHeightF = 0.017 ;-- text font size

tix = 0.5
tiy = 0.8

gsn_text_ndc(wkst,title,tix,tiy,tires) ;-- draw title
print(" - title plot done")

frame(wkst) ;-- advance title frame

;-------------------------------
;-- Labelbar plot:
;-------------------------------
;-- retrieve the contour resources for the labelbar
getvalues contour@contour
    "cnLevels" : cnlevs ;-- contour levels
    "cnFillColors" : cncols ;-- contour colors
    "cnMonoFillPattern" : mpattern ;-- contour fill pattern
end getvalues

labels = ""+cnlevs ;-- labelbar labels
nboxes = dimsizes(cnlevs)+1 ;-- number of color boxes

lbx = 0.1 ;-- labelbar x-position
lby = 0.9 ;-- labelbar y-position
lbw = 0.8 ;-- labelbar width
lbh = 0.25 ;-- labelbar height

;-- labelbar resources
lbres = True
lbres@lbAutoManage = False ;-- we want to control the labelbar
lbres@lbOrientation = "horizontal" ;-- labelbar orientation
lbres@lbLabelFontHeightF = 0.024 ;-- increase label font size
lbres@lbLabelFontThicknessF = 4. ;-- increase label font thickness
lbres@lbLabelStride = 2 ;-- label every value
lbres@lbPerimOn = False ;-- no box around labelbar
lbres@lbLabelFontColor = "black" ;-- labe font color
lbres@lbLabelAlignment = "InteriorEdges" ;-- where to draw the labels
lbres@lbMonoFillPattern = mpattern ;-- use same fill pattern as contour plot
lbres@lbMonoFillColor = False ;-- use multiple colors
lbres@lbFillColors = cncols ;-- contour colors
lbres@lbLabelStrings = labels ;-- contour labels
lbres@lbBoxMinorExtentF = 0.15 ;-- change height of labelbar boxes

lbres@vpWidthF = lbw ;-- labelbar viewport width
lbres@vpHeightF = lbh ;-- labelbar viewport height

gsn_labelbar_ndc(wksl,nboxes,labels,lbx,lby,lbres) ;-- draw labelbar

;-- text resources labelbar annotations
txres = True
txres@txFontHeightF = 0.018 ;-- units text font size

gsn_text_ndc(wksl, "[C~S~o~N~]", 0.91, 0.75, txres) ;-- add units to labelbar
print(" - labelbar plot done")

frame(wksl) ;-- advance labelbar frame

print("")