/**
* Name: NewModel
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel

/* Insert your model definition here */



//global {
//    file blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
//    geometry shape <- envelope(blockgroup_file.contents);
//
//    init {
//        create blockgroup from: blockgroup_file;
//    }
//}
//
//species blockgroup {
//    aspect default {
//        draw shape color: rgb(220,220,220) border: #black;
//    }
//}
//
//experiment main type: gui {
//    output {
//        display map background: #white {
//            species blockgroup;
//        }
//    }
//}


/**
* Name: NewModel
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/

//model NewModel

global {
    file blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
    geometry shape <- envelope(blockgroup_file.contents);

    int nb_stations <- 300; // number of seismic stations

    init {
        create blockgroup from: blockgroup_file;

        // Create seismic stations randomly inside the map
        loop i from: 0 to: nb_stations - 1 {
            point p <- any_location_in(shape);

            create seismic_station {
                location <- p;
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
        draw circle(500) color: #red border: #black;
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