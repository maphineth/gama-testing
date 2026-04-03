/**
* Name: NewModel7
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel7

/* Insert your model definition here */

//model earthquake_alert_animation

global {

    // ----------------------------
    // Dataset
    // ----------------------------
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

    int step_counter <- 0;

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

    reflex scenario_progression {
        step_counter <- step_counter + 1;

        // Step 1-20: station waits / monitoring
        if step_counter = 5 {
            ask one_of(seismic_station) {
                state <- "detecting";
                status_text <- "Earthquake detected!";
            }
        }

        // Step 2: create data packet that moves to CenterMonitor
        if step_counter = 15 {
            ask one_of(seismic_station) {
                state <- "sending";
                status_text <- "Sending data...";
                create seismic_message number: 1 {
                    location <- myself.location;
                    target_location <- one_of(centermonitor).location;
                    payload <- "Event " + event_id + " | M=" + string(event_magnitude) + " | " + label;
                }
            }
        }

        // Step 3: center sends alert after receiving data
        if step_counter = 40 {
            ask one_of(centermonitor) {
                if has_received_event {
                    state <- "alerting";
                    status_text <- "Sending alert...";
                    create alert_message number: 1 {
                        location <- myself.location;
                        target_location <- one_of(human_operator).location;
                        payload <- "ALERT: Earthquake detected, magnitude " + string(received_magnitude);
                    }
                }
            }
        }
    }
}

species seismic_station {
    string state <- "idle";
    string status_text <- "Monitoring";

    aspect default {
        rgb c <- rgb(255,0,0);
        if state = "idle" {
            c <- rgb(180,180,180);
        }
        if state = "detecting" {
            c <- rgb(255,140,0);
        }
        if state = "sending" {
            c <- rgb(255,0,0);
        }

        draw circle(4) color: c border: #black;
        draw "Seismic Station" at: location + {0, 6} color: #black;
        draw status_text at: location + {0, -6} color: #black;
    }
}

species centermonitor {
    string state <- "waiting";
    string status_text <- "Waiting data";
    bool has_received_event <- false;

    string received_event_id <- "";
    float received_magnitude <- 0.0;
    string received_label <- "";
    string received_time <- "";

    action receive_event {
        has_received_event <- true;
        state <- "processing";
        status_text <- "Event received";
        received_event_id <- event_id;
        received_magnitude <- event_magnitude;
        received_label <- label;
        received_time <- event_time;

        write "CenterMonitor received earthquake data.";
    }

    aspect default {
        rgb c <- rgb(100,149,237);
        if state = "processing" {
            c <- rgb(30,144,255);
        }
        if state = "alerting" {
            c <- rgb(138,43,226);
        }

        draw square(6) color: c border: #black;
        draw "CenterMonitor" at: location + {0, 6} color: #black;
        draw status_text at: location + {0, -6} color: #black;
    }
}

species human_operator {
    string state <- "waiting";
    string alert_status <- "No alert";

    action receive_alert {
        state <- "alert_received";
        alert_status <- "Alert received!";
        write "Operator received the alert.";
    }

    aspect default {
        rgb c <- rgb(34,139,34);
        if state = "alert_received" {
            c <- rgb(255,215,0);
        }

        draw triangle(5) color: c border: #black;
        draw "Operator" at: location + {0, 6} color: #black;
        draw alert_status at: location + {0, -6} color: #black;
    }
}

species seismic_message {
    point target_location;
    string payload <- "";

    reflex move_message {
        location <- location + (target_location - location) / 8.0;

        if distance_to(target_location) < 1.0 {
            ask one_of(centermonitor) {
                do receive_event;
            }
            do die;
        }
    }

    aspect default {
        draw circle(1.5) color: #orange border: #black;
        draw "DATA" at: location + {0, 3} color: #black;
    }
}

species alert_message {
    point target_location;
    string payload <- "";

    reflex move_alert {
        location <- location + (target_location - location) / 8.0;

        if distance_to(target_location) < 1.0 {
            ask one_of(human_operator) {
                do receive_alert;
            }
            do die;
        }
    }

    aspect default {
        draw circle(1.5) color: #yellow border: #black;
        draw "ALERT" at: location + {0, 3} color: #black;
    }
}

experiment main type: gui {
    output {
        display earthquake_flow background: #white {
            species seismic_station aspect: default;
            species centermonitor aspect: default;
            species human_operator aspect: default;
            species seismic_message aspect: default;
            species alert_message aspect: default;
        }
    }
}