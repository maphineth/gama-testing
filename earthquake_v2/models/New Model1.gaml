/**
* Name: NewModel1
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel1

/* Insert your model definition here */

//
//global {
//    file la_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
//    csv_file stations_file <- csv_file("../includes/stations_unique.csv");
//
//    geometry shape <- envelope(la_file.contents);
//
//    init {
//        // LA map
//        create blockgroup from: la_file;
//
//        // Read unique stations from CSV
//        matrix station_data <- matrix(stations_file);
//
//        // start at 1 to skip the CSV header
//        loop i from: 1 to: length(station_data) - 1 {
//            list row <- station_data at i;
//
//            create seismic_station number: 1 {
//                name <- string(row at 0);
//                lat <- float(row at 1);
//                lon <- float(row at 2);
//
//                // x = longitude, y = latitude
//                location <- point(lon, lat);
//            }
//        }
//    }
//}
//
//species blockgroup {
//    aspect default {
//        draw shape color: rgb(235,235,235) border: rgb(180,180,180);
//    }
//}
//
//species seismic_station {
//    string name;
//    float lat;
//    float lon;
//
//    aspect default {
//        draw circle(800) color: #red;
//        draw name at: location + {1000,1000} color: #black font: font("Arial", 8);
//    }
//}
//
//experiment main type: gui {
//    output {
//        display map background: #white {
//            species blockgroup;
//            species seismic_station;
//        }
//    }
//}


//model NewModel1

//global {
//
//    // LA blockgroup shapefile
//    file la_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
//
//    // seismic stations CSV
//    file stations_file <- file("../includes/stations_unique.csv");
//
//    geometry shape <- envelope(la_file.contents);
//
//    init {
//
//        // Draw LA map
//        create blockgroup from: la_file;
//
//        // Read CSV rows
//        list<list> rows <- stations_file.contents;
//
//        // Skip header (start at 1)
//        loop i from: 1 to: length(rows) - 1 {
//
//            list row <- rows[i];
//
//            float lon <- float(row[2]);
//            float lat <- float(row[1]);
//
//            create seismic_station {
//                name <- string(row[0]);
//                location <- point(lon, lat);
//            }
//
//        }
//
//    }
//}
//
//
//species blockgroup {
//
//    aspect default {
//        draw shape color: rgb(235,235,235)
//            border: rgb(180,180,180);
//    }
//
//}
//
//
//species seismic_station {
//
//    string name;
//
//    aspect default {
//
//        // draw station as red dot
//        draw circle(800) color: #red;
//
//    }
//
//}
//
//
//experiment main type: gui {
//
//    output {
//
//        display map background: #white {
//
//            species blockgroup;
//            species seismic_station;
//
//        }
//
//    }
//
//}


//model NewModel1

global {
    file la_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
    csv_file stations_file <- csv_file("../includes/stations_unique.csv");

    geometry shape <- envelope(la_file.contents);

    init {
        create blockgroup from: la_file;

        list<list> rows <- stations_file.contents;

        loop i from: 1 to: length(rows) - 1 {
            list row <- rows[i];

            float lat <- float(row[1]);
            float lon <- float(row[2]);

            create seismic_station number: 1 {
                name <- string(row[0]);
                location <- point(lon, lat);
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
        draw circle(500) at: location color: #red;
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