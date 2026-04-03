/**
* Name: NewModel4
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel4

/* Insert your model definition here */

//global {
//    file blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
//
//    int nb_stations <- 300;
//
//    init {
//        create blockgroup from: blockgroup_file;
//
//        // Create stations only inside Los Angeles blockgroups
//        loop i from: 0 to: nb_stations - 1 {
//            blockgroup bg <- one_of(blockgroup);
//
//            create seismic_station {
//                location <- any_location_in(bg.shape);
//            }
//        }
//    }
//}
//
//species blockgroup {
//    aspect default {
//        draw shape color: rgb(220,220,220) border: #black;
//    }
//}
//
//species seismic_station {
//    aspect default {
//        draw circle(500) color: #red border: #black;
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


//model NewModel

global {
    file blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
    int nb_stations <- 300;

    init {
        create blockgroup from: blockgroup_file;

        loop i from: 1 to: nb_stations {
            blockgroup bg <- one_of(blockgroup);
            if (bg != nil) {
                create seismic_station {
                    location <- any_location_in(bg.shape);
                }
            }
        }
    }
}

species blockgroup {
    aspect default {
        draw shape color: rgb(220,220,220) border: #black;
    }
}

species seismic_station {
    aspect default {
        draw circle(200) color: #red border: #black;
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