// Opening image & processing
close("*");
run("Open...");
fileName = File.name; //Get File Name
run("Set Scale...", "distance=0 known=0 unit=pixel");
run("8-bit");
run("Enhance Contrast...", "saturated=0 normalize equalize");

// Eliminating unecessary parts of the retina
if(roiManager("count") >= 1) {
	roiManager("Select", 0);
	run("Make Inverse");
	run("Clear", "slice");
	Roi.selectNone	
	
	cilliaryNum = roiManager("count") - 1;
	print(cilliaryNum);
	
	for (i = 1; i < (cilliaryNum + 1); i++) {
		roiManager("Select", i);
		run("Clear", "slice");
		Roi.selectNone
	}
}


//Measure avascular area

answer = 1;
totalAvascArea = 0;

while (answer == 1) { 
	setTool("freehand)");
	waitForUser("Broadly circle avascular region (if in an overlapped region, skip for now) on any given leaflet, then press OK");
	
	Overlay.addSelection("red");
	
	getSelectionBounds(x, y, width, height);
	run("Duplicate...", " ");
	Roi.selectNone
	zoomedAvasc = getTitle();
	run("Statistical Region Merging", "q=5 showaverages");
	setOption("ScaleConversions", true);
	run("8-bit");
	tempTitle = getTitle();
	run("Find Connected Regions", "display_one_image regions_must regions_for_values_over=32 minimum_number_of_points=100 stop_after=-1");
	close(tempTitle);
	run("Add Image...", "image=" + zoomedAvasc + " x=0 y=0 opacity=75 zero");
	setTool("wand");
	run("Add Slice");	
	
	close(zoomedAvasc);
	
	while (answer == 1) {
		waitForUser("Shift + left click as many relevant areas as possible. TIP: Select and delete irrelevant areas. Click OK when completed.");
		getStatistics(avascArea);
		run("Clear", "slice");
		print(avascArea);
		totalAvascArea += avascArea;
		
		answer = getBoolean("Measure more regions?", "Select More", "Choose new area");
	}
	
	close(zoomedAvasc);
	close("All connected regions");
	close("LiveWire Parameter Configuration");
	
	selectImage(fileName);
	Roi.selectNone;
	
	answer = getBoolean("Measure more areas?", "Yes", "No");
}

// Measuring Overlapped Avascular Area

totalOverlapArea = 0;
answer = getBoolean("Are there any avascular areas located in overlapping regions?", "Yes", "No");

while (answer == 1) {
	setTool("freehand");
	waitForUser("Using the freehand tool, Broadly circle one of the overlapped regions, then press OK");
	
	Overlay.addSelection("green");
	
	getSelectionBounds(x, y, width, height);
	run("Duplicate...", " ");
	Roi.selectNone
	zoomedAvasc = getTitle();
	run("Statistical Region Merging", "q=5 showaverages");
	setOption("ScaleConversions", true);
	run("8-bit");
	tempTitle = getTitle();
	run("Find Connected Regions", "display_one_image regions_must regions_for_values_over=32 minimum_number_of_points=100 stop_after=-1");
	close(tempTitle);
	run("Add Image...", "image=" + zoomedAvasc + " x=0 y=0 opacity=75 zero");
	setTool("wand");
	run("Add Slice");
	
	waitForUser("Shift + left click as many relevant areas as possible. TIP: Select and delete irrelevant areas. Click OK when completed.");
	getStatistics(overlapArea);
	print(overlapArea);
	totalAvascAreaArea += (2 * overlapArea);
	
	close(zoomedAvasc);
	close("All connected regions");
	close("LiveWire Parameter Configuration");
	
	// Prompt user
	answer = getBoolean("Measure another?", "Yes", "No");
}

showText("Results","Total avascular area: " + totalAvascArea);