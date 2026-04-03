/**
* Name: NewModel10
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel10

/* Insert your model definition here */

///**
//* Name: NewModel9
//* Based on the internal empty template. 
//* Author: inria
//* Tags: 
//*/
//
//
//model NewModel9
//
///* Insert your model definition here */
//
///**
//* Name: EarthquakeAlertSystemMerged
//* Merged version:
//* - area + many seismic stations from NewModel3
//* - step-by-step alert workflow from NewModel8
//*/
//
////model EarthquakeAlertSystemMerged
//
//global {
//
//    // -----------------------------
//    // MAP / AREA
//    // -----------------------------
//    file blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
//    geometry world_shape <- envelope(blockgroup_file.contents);
//
//    int nb_stations <- 300;
//
//    // -----------------------------
//    // EARTHQUAKE EVENT DATA
//    // -----------------------------
//    string event_id <- "47";
//    string event_time <- "2011-01-12T023814.440000";
//    float event_magnitude <- 5.0;
//    float event_latitude <- 27.2258;
//    float event_longitude <- -111.5023;
//    float event_depth <- 10.0; 
//
//    string label <- "medium";
//
//    // -----------------------------
//    // STEP-BY-STEP CONTROL
//    // -----------------------------
//    int current_step <- 0;
//    int wait_cycles <- 0;
//    int delay_steps <- 30;
//    bool finished <- false;
//
//    // the selected station that will detect the event
//    seismic_station active_station;
//
//    init {
//        // Create map polygons
//        create blockgroup from: blockgroup_file;
//
//        // Create many seismic stations randomly in the area
//        loop i from: 0 to: nb_stations - 1 {
//            point p <- any_location_in(world_shape);
//            create seismic_station {
//                location <- p;
//                station_id <- "ST_" + string(i);
//            }
//        }
//
//        // Choose one station as the active one
//        active_station <- one_of(seismic_station);
//
//        if active_station != nil {
//            ask active_station {
//                is_active <- true;
//                status <- "Selected station";
//            }
//        }
//
//        // Create CenterMonitor near the center of the map
//        create centermonitor number: 1 {
//            location <- centroid(world_shape);
//        }
//
//        // Create Operator a bit to the right of the center
//        create human_operator number: 1 {
//            point c <- centroid(world_shape);
//            location <- c + {20000, 0};
//        }
//    }
//
//    reflex scenario when: not finished and active_station != nil {
//        wait_cycles <- wait_cycles + 1;
//
//        if (wait_cycles >= delay_steps) {
//            switch current_step {
//
//                match 0 {
//                    ask active_station {
//                        do detect_event;
//                    }
//                    current_step <- 1;
//                }
//
//                match 1 {
//                    ask active_station {
//                        do send_to_monitor;
//                    }
//                    current_step <- 2;
//                }
//
//                match 2 {
//                    ask one_of(centermonitor) {
//                        do process_event;
//                    }
//                    current_step <- 3;
//                }
//
//                match 3 {
//                    ask one_of(centermonitor) {
//                        do send_alert_to_operator;
//                    }
//                    current_step <- 4;
//                }
//
//                match 4 {
//                    ask one_of(human_operator) {
//                        do receive_alert;
//                    }
//                    current_step <- 5;
//                    finished <- true;
//                }
//            }
//
//            wait_cycles <- 0;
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
//
//    string station_id <- "";
//    string detected_event_id <- "";
//    float detected_magnitude <- 0.0;
//    string detected_label <- "";
//    string detected_time <- "";
//    string status <- "Idle";
//    bool is_active <- false;
//
//    action detect_event {
//        status <- "Detecting earthquake";
//        detected_event_id <- event_id;
//        detected_magnitude <- event_magnitude;
//        detected_label <- label;
//        detected_time <- event_time;
//
//        write "STEP 1: Seismic station " + station_id + " detected earthquake " + detected_event_id;
//    }
//
//    action send_to_monitor {
//        status <- "Sending to CenterMonitor";
//
//        ask one_of(centermonitor) {
//            event_id_received <- myself.detected_event_id;
//            magnitude_received <- myself.detected_magnitude;
//            label_received <- myself.detected_label;
//            time_received <- myself.detected_time;
//            station_received <- myself.station_id;
//            status <- "Event received";
//        }
//
//        write "STEP 2: Seismic station " + station_id + " sent earthquake data to CenterMonitor";
//    }
//
//    aspect default {
//        if is_active {
//            draw circle(1200) color: #red border: #black;
//            draw station_id at: location + {0, 2500} color: #black;
//            draw status at: location + {0, -2500} color: #black;
//        } else {
//            draw circle(700) color: #orange border: #black;
//        }
//    }
//}
//
//species centermonitor {
//
//    string event_id_received <- "";
//    float magnitude_received <- 0.0;
//    string label_received <- "";
//    string time_received <- "";
//    string station_received <- "";
//    string generated_alert <- "";
//    string status <- "Waiting";
//
//    action process_event {
//        status <- "Processing event";
//
//        write "STEP 3: CenterMonitor received event " + event_id_received + " from station " + station_received;
//        write "Magnitude: " + string(magnitude_received) + ", label: " + label_received;
//
//        if (magnitude_received >= 5.0) {
//            generated_alert <- "ALERT: Earthquake detected. Event ID: " + event_id_received +
//                               ", station: " + station_received +
//                               ", magnitude: " + string(magnitude_received) +
//                               ", time: " + time_received;
//        } else {
//            generated_alert <- "INFO: Weak earthquake detected. Event ID: " + event_id_received;
//        }
//    }
//
//    action send_alert_to_operator {
//        status <- "Sending alert";
//
//        ask one_of(human_operator) {
//            pending_alert <- myself.generated_alert;
//            status <- "Alert pending";
//        }
//
//        write "STEP 4: CenterMonitor sent alert to Operator";
//    }
//
//    aspect default {
//        draw square(2000) color: #blue border: #black;
//        draw "CenterMonitor" at: location + {0, 3000} color: #black;
//        draw status at: location + {0, -3000} color: #black;
//    }
//}
//
//species human_operator {
//
//    string pending_alert <- "";
//    string alert_status <- "No alert";
//    string status <- "Waiting";
//
//    action receive_alert {
//        alert_status <- pending_alert;
//        status <- "Alert received";
//
//        write "STEP 5: Operator received alert: " + alert_status;
//    }
//
//    aspect default {
//        draw triangle(1800) color: #green border: #black;
//        draw "Operator" at: location + {0, 3000} color: #black;
//        draw status at: location + {0, -3000} color: #black;
//    }
//}
//
//experiment main type: gui {
//    output {
//        display map background: #white {
//            species blockgroup aspect: default;
//            species seismic_station aspect: default;
//            species centermonitor aspect: default;
//            species human_operator aspect: default;
//        }
//    }
//}




/**
* Name: NewModel9
* Merged version:
* - area + many seismic stations
* - step-by-step alert workflow
*/


global {

    // Map / area
    file blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
    geometry shape <- envelope(blockgroup_file.contents);

    int nb_stations <- 300;

    // Earthquake event data
    string event_id <- "47";
    string event_time <- "2011-01-12T023814.440000";
    float event_magnitude <- 5.0;
    float event_latitude <- 27.2258;
    float event_longitude <- -111.5023;
    float event_depth <- 10.0;

    string label <- "medium";

    // Step-by-step control
    int current_step <- 0;
    int wait_cycles <- 0;
    int delay_steps <- 30;
    bool finished <- false;

    seismic_station active_station;

    // Actual LA County area (union of all block groups, not the bounding envelope)
    geometry la_area;

    init {
        create blockgroup from: blockgroup_file;

        // Build the true LA County geometry so stations stay inside the county
        la_area <- union(blockgroup collect each.shape);

        loop i from: 0 to: nb_stations - 1 {
            point p <- any_location_in(la_area);
            create seismic_station {
                location <- p;
                station_id <- "ST_" + string(i);
            }
        }

        active_station <- one_of(seismic_station);

        if active_station != nil {
            ask active_station {
                is_active <- true;
                status <- "Selected station";
            }
        }

        // Pin CenterMonitor to the true centroid of LA County
        point la_centroid <- centroid(la_area);
        create centermonitor number: 1 {
            location <- la_centroid;
        }

        // Place Operator slightly east of CenterMonitor, still inside the county
        create human_operator number: 1 {
            location <- la_centroid + {40000, 0};
        }
    }

    reflex scenario when: not finished and active_station != nil {
        wait_cycles <- wait_cycles + 1;

        if (wait_cycles >= delay_steps) {
            switch current_step {

                match 0 {
                    ask active_station {
                        do detect_event;
                    }
                    current_step <- 1;
                }

                match 1 {
                    ask active_station {
                        do send_to_monitor;
                    }
                    current_step <- 2;
                }

                match 2 {
                    ask one_of(centermonitor) {
                        do process_event;
                    }
                    current_step <- 3;
                }

                match 3 {
                    ask one_of(centermonitor) {
                        do send_alert_to_operator;
                    }
                    current_step <- 4;
                }

                match 4 {
                    ask one_of(human_operator) {
                        do receive_alert;
                    }
                    current_step <- 5;
                    finished <- true;
                }
            }

            wait_cycles <- 0;
        }
    }
}

species blockgroup {
    aspect default {
        draw shape color: rgb(220,220,220) border: #black;
    }
}

species seismic_station {

    string station_id <- "";
    string detected_event_id <- "";
    float detected_magnitude <- 0.0;
    string detected_label <- "";
    string detected_time <- "";
    string status <- "Idle";
    bool is_active <- false;

    action detect_event {
        status <- "Detecting earthquake";
        detected_event_id <- event_id;
        detected_magnitude <- event_magnitude;
        detected_label <- label;
        detected_time <- event_time;

        write "STEP 1: Seismic station " + station_id + " detected earthquake " + detected_event_id;
    }

    action send_to_monitor {
        status <- "Sending to CenterMonitor";

        ask one_of(centermonitor) {
            event_id_received <- myself.detected_event_id;
            magnitude_received <- myself.detected_magnitude;
            label_received <- myself.detected_label;
            time_received <- myself.detected_time;
            station_received <- myself.station_id;
            status <- "Event received";
        }

        write "STEP 2: Seismic station " + station_id + " sent earthquake data to CenterMonitor";
    }

    aspect default {
        if is_active {
            draw circle(1200) color: #red border: #black;
            draw station_id at: location + {0, 2500} color: #black;
            draw status at: location + {0, -2500} color: #black;
        } else {
            draw circle(700) color: #orange border: #black;
        }
    }
}

species centermonitor {

    string event_id_received <- "";
    float magnitude_received <- 0.0;
    string label_received <- "";
    string time_received <- "";
    string station_received <- "";
    string generated_alert <- "";
    string status <- "Waiting";

    action process_event {
        status <- "Processing event";

        write "STEP 3: CenterMonitor received event " + event_id_received + " from station " + station_received;
        write "Magnitude: " + string(magnitude_received) + ", label: " + label_received;

        if (magnitude_received >= 5.0) {
            generated_alert <- "ALERT: Earthquake detected. Event ID: " + event_id_received +
                               ", station: " + station_received +
                               ", magnitude: " + string(magnitude_received) +
                               ", time: " + time_received;
        } else {
            generated_alert <- "INFO: Weak earthquake detected. Event ID: " + event_id_received;
        }
    }

    action send_alert_to_operator {
        status <- "Sending alert";

        ask one_of(human_operator) {
            pending_alert <- myself.generated_alert;
            status <- "Alert pending";
        }

        write "STEP 4: CenterMonitor sent alert to Operator";
    }

    aspect default {
        draw square(6000) color: #blue border: #black;
        draw "CenterMonitor" at: location + {0, 8000} color: #black font: font("Arial", 14, #bold);
        draw status at: location + {0, -8000} color: #black font: font("Arial", 12, #plain);
    }
}

species human_operator {

    string pending_alert <- "";
    string alert_status <- "No alert";
    string status <- "Waiting";

    action receive_alert {
        alert_status <- pending_alert;
        status <- "Alert received";

        write "STEP 5: Operator received alert: " + alert_status;
    }

    aspect default {
        draw triangle(5000) color: #green border: #black;
        draw "Operator" at: location + {0, 8000} color: #black font: font("Arial", 14, #bold);
        draw status at: location + {0, -8000} color: #black font: font("Arial", 12, #plain);
    }
}

experiment main type: gui {
    output {
        display map background: #white {
            species blockgroup;
            species seismic_station;
            species centermonitor;
            species human_operator;
        }
    }
}