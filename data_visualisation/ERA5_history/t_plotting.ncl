dir = "../../datasets/ERA5_history/"
filename = "data_stream-oper_stepType-instant.nc"
filepath = dir + filename



f = addfile(filepath, "r")
; print(f)

; Extracting independent variables (1D arrays)
; The elapsed time since 1970; 
; minimum=-3.787e8 s, which corresponds to -12 years, so 1258
; maximum=1.720e9, which corresponds to +54.5 years, so 2024 and 1/2
t = f->valid_time ; 
lev = f->pressure_level ; pressure levels
lon = f->longitude ; longitude
lat = f->latitude ; latitude

; Extracting dependent variables (4D arrays)
; cc = f->cc ; "fraction of cloud cover" values
; o3 = f->o3 ; Ozone mass mixing ration
; r = f->r ; relative humidity
; t = f->t ; temperature (K)
; u = f->u ; U component of wind (eastward wind)
; v = f->v ; V component of wind (northward wind)

; Define which time index and pressure level you want to plot
time_index = 0          ; Adjust as needed for specific time
pressure_index = 2      ; Adjust as needed for specific pressure level
; Defining an array of pressure levels (indices) to plot
pressure_indeces = (/0,4,8/) 
print(pressure_indeces(0))
print(pressure_indeces(1))
print(pressure_indeces(2))

; Extract t data for specific time and pressure level
contour_indices = pressure_indeces  ; Adjust this index based on your needs (e.g., select a specific level)
contour_data_0 = f->t(time_index, pressure_indeces(0), :, :)  ; This will give you a 2D array for latitude and longitude
contour_data_1 = f->t(time_index, pressure_indeces(1), :, :)
contour_data_2 = f->t(time_index, pressure_indeces(2), :, :)

;-- contour plot workstation
wks_type = "png"
wks_type@wkWidth = 2500
wks_type@wkHeight = 2500
wks_type@wkForegroundColor = "black"
wks_type@wkBackgroundOpacityF = 0.0
wks = gsn_open_wks(wks_type, "../../output_plots/scratch/t_world_map")

;-- title plot workstation
title = "Air Temperature in 1958"
wkst_type = "png"
wkst_type@wkWidth = 2500
wkst_type@wkHeight = 2500
wkst = gsn_open_wks(wkst_type, "../../output_plots/scratch/plot_title")

;-- labelbar plot workstation
wksl_type = "png"
wksl_type@wkWidth = 2500
wksl_type@wkHeight = 2500
wksl = gsn_open_wks(wksl_type, "../../output_plots/scratch/plot_labelbar")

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

; Set manual contour levels
res@cnLevelSelectionMode = "AutomaticLevels" ;-- use manual contour line levels (to define min and man contour values and spacing)
; res@cnMinLevelValF = 0  ; Set this to the minimum value from your data
; res@cnMaxLevelValF = 0  ; Set this to the maximum value from your data
; res@cnLevelSpacingF = 0.1 ;-- contour interval


; Disable bottom axis and its labels
res@tmXUseBottom = False ;-- use bottom x-axis
res@tmXBOn = False ;-- turn on/off tickmarks at bottom axis

; Disable right axis ticks and labels
res@tmYROn = False     
res@tmYRLabelsOn = False

; Enable left axis, its ticks and labels
res@tmYLOn = True ;-- turn on/off tickmarks at left axis
res@tmYLLabelsOn = True ;-- draw tickmark labels
res@tmYUseLeft = True ;-- Ensure left axis is used
res@tmYLMajorLineColor = "black" ;-- choose left y-axis color
res@tmYLLabelFontColor = "black" ;-- choose left y-axis label color

; Enable top axis ticks, labels
res@tmXTOn = True ;-- turn on/off tickmarks at top axis
res@tmXTLabelsOn = True ;-- draw tickmark labels
res@tmXUseBottom = False ;-- Do not use bottom-axis settings for the top-axis
res@tmXTMajorLineColor = "black" ;-- choose top x-axis color
res@tmXTLabelFontColor = "black" ;-- choose top x-axis label color


; res@mpGeophysicalLineThicknessF = 4.0 ;-- increase coastal outlines thicker
; res@mpFillOn = False ;-- fill land areas?



res@lbLabelBarOn = False ;-- draw labelbar


; Create the contour plot using the specified pressure level index
contour = gsn_csm_contour_map(wks, contour_data_0, res) ;-- create plot; advance contour frame
; print("Contour plot done: level = " + sprinti("%4i", toint(lev(contour_index)/100)) + " hPa")
contour = gsn_csm_contour_map(wks, contour_data_1, res)
contour = gsn_csm_contour_map(wks, contour_data_2, res)



;-------------------------------
;-- Title plot:
;-------------------------------
tires = True
tires@txJust = "CenterCenter" ;-- text justification
tires@txFontHeightF = 0.017 ;-- text font size

tix = 0.5
tiy = 0.8

gsn_text_ndc(wkst,title,tix,tiy,tires) ;-- draw title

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
lbres@lbAutoManage = False ;-- we want to manually control the labelbar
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

gsn_text_ndc(wksl, "[K]", 0.91, 0.75, txres) ;-- add units to labelbar

frame(wksl) ;-- advance labelbar frame