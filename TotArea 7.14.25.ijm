// Reset previous data
close("*");
roiManager("reset");

// Preliminary Image Processing
run("Open...");
path = getDir("file");
fileName = File.name; //Get File Name
run("Set Scale...", "distance=0 known=0 unit=pixel");
run("Brightness/Contrast...");
waitForUser("Measure Total Area", "Adjust brightness as needed. Click OK when completed");
close("B&C");
run("8-bit");
run("Enhance Contrast...", "saturated=0 normalize equalize");
run("Remove Outliers...", "radius=20 threshold=10 which=Bright");
run("Replace value", "pattern=29 replacement=0");
run("Replace value", "pattern=30 replacement=0");
run("Replace value", "pattern=31 replacement=0");
run("Enhance Local Contrast (CLAHE)", "blocksize=50 histogram=256 maximum=3 mask=*None* fast_(less_accurate)");
run("Enhance Local Contrast (CLAHE)", "blocksize=50 histogram=256 maximum=3 mask=*None* fast_(less_accurate)");
run("Subtract Background...", "rolling=50");

// Obtaining Selection Regions

run("Statistical Region Merging", "q=10 showaverages");
setOption("ScaleConversions", true);
run("8-bit");
run("Threshold...");
setOption("BlackBackground", true);
waitForUser("Measure Total Area", "Adjust threshold as needed. Click OK when completed");
run("Convert to Mask");
close("Threshold")

// Measuring Total Retinal Area

TotalArea = 0;
close("\\Others");
setTool("wand");
waitForUser("Measure Total Area", "Shift + left click all leaflets for total area measurement. Click OK when completed");
getStatistics(TotalArea);
retinalArea = TotalArea;
roiManager("Add");
roiManager("Select", 0);
roiManager("Rename", "TRA");
print(retinalArea);
close();

// Re-open Image with less processing

open(path + fileName);
run("Set Scale...", "distance=0 known=0 unit=pixel");
run("8-bit");
run("Enhance Contrast...", "saturated=0 normalize equalize");
roiManager("Select", 0);
waitForUser("Measure Total Area", "Edit selection if needed using freehand selection tool. To undo edits, click out of the selection, then select 'TRA' in the ROI Manager window. Click OK when completed");
roiManager("Update");
run("Make Inverse");
run("Clear", "slice");
Roi.selectNone

// Measuring Overlapped Area

totalOverlapArea = 0;
overlapCount = 0;
answer = getBoolean("Are there any overlapped areas?", "Yes", "No");

while (answer == 1) {
	overlapCount += 1;
	setTool("freehand");
	waitForUser("Using the freehand tool, manually circle one of the overlapped regions, then press OK");
	
	Overlay.addSelection("green");
	
	getSelectionBounds(x, y, width, height);
	getStatistics(overlapArea);
	print(overlapArea);
	totalOverlapArea += overlapArea;

	answer = getBoolean("Measure more overlapped areas?", "Yes", "No");
}

// Measuring Cilliary Body

totalCilliaryArea = 0;
cilliaryCount = 0;
answer = getBoolean("Measure non-retinal areas?", "Yes", "No");

while (answer == 1) { //Measure cilliary body loops
	setTool("freehand");
	waitForUser("Broadly circle non-retinal region on any given leaflet, then press OK");
	getSelectionBounds(x, y, width, height);	
	run("Duplicate...", " ");
	Roi.selectNone
	zoomedCilliary = getTitle();
	run("Statistical Region Merging", "q=5 showaverages");
	setOption("ScaleConversions", true);
	run("8-bit");
	tempTitle = getTitle();
	run("Find Connected Regions", "display_one_image regions_must regions_for_values_over=32 minimum_number_of_points=100 stop_after=-1");
	close(tempTitle);
	run("Add Image...", "image=" + zoomedCilliary + " x=0 y=0 opacity=75 zero");
	setTool("wand");
	run("Add Slice");
	close(zoomedCilliary);
	
	while(answer == 1) {
		cilliaryCount = cilliaryCount + 1;
		waitForUser("Select as many relevant areas as possible. Use the scroll bar at the bottom to change views. \nTIP: Select and delete irrelevant areas. Click OK when completed.");
		getSelectionCoordinates(xpoints, ypoints);
		getStatistics(cilliaryArea);
		run("Clear", "slice");
		print(cilliaryArea);
		totalCilliaryArea += cilliaryArea;
		
		// Math
	
		for (i = 0; i < xpoints.length; i++) {
			xpoints[i] = xpoints[i] + x;
		}
		
		for (i = 0; i < ypoints.length; i++) {
			ypoints[i] = y + ypoints[i];
		}
		
		// Delete from original image
		selectImage(fileName);
		Roi.selectNone;
		makeSelection("freehand", xpoints, ypoints);
		run("Clear", "slice");
		
		roiManager("Add");
		roiManager("Select", cilliaryCount);
		roiManager("Rename", "cilliary");
		
		// Go back to zoomed region
		selectImage("All connected regions");
		answer = getBoolean("Measure more regions?", "Select More", "Choose new area");
	}
	
	close("All connected regions");
	close("LiveWire Parameter Configuration");

	answer = getBoolean("Measure more cilliary bodies?", "Yes", "No");
}

retinalArea += totalOverlapArea;
retinalArea -= totalCilliaryArea;

showText("Results","Total area: " + TotalArea + "\nOverlap Area: " + totalOverlapArea + "\nCilliary Body Area: " + totalCilliaryArea + "\nRetinal Area: " + retinalArea);