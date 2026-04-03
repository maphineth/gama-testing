/**
* Name: NewModel8
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel8

/**
* Name: EarthquakeAlertSystem
* Based on the internal empty template.
* Author: inria
* Tags:
*/

//model EarthquakeAlertSystem

/**
* Static earthquake detection and alert simulation
* Flow:
* Seismic Station -> CenterMonitor (Cloud) -> Operator
*/

global {

    string event_id <- "47";
    string event_time <- "2011-01-12T023814.440000";
    float event_magnitude <- 5.0;
    float event_latitude <- 27.2258;
    float event_longitude <- -111.5023;
    float event_depth <- 10.0;

    string mts_id <- "1789";
    string station_name <- "AZ.BZN";
    float station_latitude <- 33.4915;
    float station_longitude <- -116.667;
    int timestamp <- 1294799894;

    float dimension_E <- 0.00157838156179;
    float dimension_N <- 0.112233029676;
    float dimension_Z <- 0.031921433813;

    string label <- "medium";

    int current_step <- 0;
    int wait_cycles <- 0;
    int delay_steps <- 20;
    bool finished <- false;

    init {
        create seismic_station number: 1 {
            location <- {20, 50};
        }

        create centermonitor number: 1 {
            location <- {50, 50};
        }

        create human_operator number: 1 {
            location <- {80, 50};
        }
    }

    reflex scenario when: not finished {
        wait_cycles <- wait_cycles + 1;

        if (wait_cycles >= delay_steps) {
            switch current_step {
                match 0 {
                    ask one_of(seismic_station) {
                        do detect_event;
                    }
                    current_step <- 1;
                }

                match 1 {
                    ask one_of(seismic_station) {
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

species seismic_station {

    string station_id <- "";
    string detected_event_id <- "";
    float detected_magnitude <- 0.0;
    string detected_label <- "";
    string detected_time <- "";
    string status <- "Idle";

    init {
        station_id <- station_name;
    }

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
        draw circle(3) color: #red border: #black;
        draw "Seismic Station" at: location + {0, 4} color: #black;
        draw status at: location + {0, -5} color: #black;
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
        draw square(5) color: #blue border: #black;
        draw "CenterMonitor" at: location + {0, 5} color: #black;
        draw status at: location + {0, -5} color: #black;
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
        draw triangle(4) color: #green border: #black;
        draw "Operator" at: location + {0, 5} color: #black;
        draw status at: location + {0, -5} color: #black;
    }
}

experiment main type: gui {
    output {
        display alert_system background: #white {
            species seismic_station aspect: default;
            species centermonitor aspect: default;
            species human_operator aspect: default;
        }
    }
}