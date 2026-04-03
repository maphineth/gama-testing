/**
* Name: NewModel2
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel2

/* Insert your model definition here */

//model NewModel1

global {
    file la_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
    file stations_txt <- file("../includes/event_47.txt");

    geometry shape <- envelope(la_file.contents);

    init {
        create blockgroup from: la_file;

        // Read the text file line by line
        list<string> lines <- stations_txt.contents;

        // To avoid creating the same station many times
        list<string> created_stations <- [];

        // Skip the header: start from line 1
        loop i from: 1 to: length(lines) - 1 {
            string line <- lines[i];

            // Split each line by spaces
            list<string> parts <- line split_with: " ";

            // Safety check: only process valid rows
            if length(parts) >= 10 {
                string station_name <- parts[7];
                float lat <- float(parts[8]);
                float lon <- float(parts[9]);

                if !(station_name in created_stations) {
                    created_stations <- created_stations + [station_name];

                    create seismic_station {
                        name <- station_name;
                        location <- point(lon, lat);
                    }
                }
            }
        }
    }
}

species blockgroup {
    aspect default {
        draw shape color: rgb(235,235,235) border: rgb(180,180,180);
    }
}

species seismic_station {
    string name;

    aspect default {
        draw circle(0.03) at: location color: #red;
    }
}

experiment main type: gui {
    output {
        display map background: #white {
            species blockgroup;
            species seismic_station;
        }
    }
}