/**
* Name: NewModel12
* Based on the internal empty template. 
* Author: inria
* Tags: 
*/


model NewModel12

/* Insert your model definition here */

/**
 * Name:   NewModel11
 * Based on BPMN (Pool: Operator | CentralMonitor | SeismicStation)
 *
 * Workflow
 *  [Operator]        STEP 0 - Create Mission
 *  [CentralMonitor]  STEP 1 - Decompose Mission  (split LA County into zones)
 *  [CentralMonitor]  STEP 2 - Allocate/Assign Sub-Mission to stations per zone
 *  [SeismicStation]  STEP 3 - Accept Mission + Transmit Data
 *  [CentralMonitor]  STEP 4 - Aggregate Data
 *  [CentralMonitor]  STEP 5 - Analyse Data -> Decision Gateway
 *                              Condition Met  -> STEP 6 Send Alert
 *                              Not Met        -> Operator Re-adapts -> back to STEP 2
 *  [CentralMonitor]  STEP 6 - Send the Alert
 *  [Operator]        STEP 7 - Acknowledge Alert  (end event)
 */

//model NewModel11

global {

    // ── MAP ──────────────────────────────────────────────────────────────────
    file     blockgroup_file <- file("../includes/tl_2020_06_blockgroup_LACounty.shp");
    geometry shape           <- envelope(blockgroup_file.contents);
    geometry la_area;                       // true LA County polygon (union of block groups)

    // ── SIMULATION PARAMETERS ────────────────────────────────────────────────
    int   nb_stations  <- 300;
    int   nb_cols      <- 3;           // grid columns for zone decomposition
    int   nb_rows      <- 3;           // grid rows  for zone decomposition

    // Earthquake event reference data
    string event_id        <- "47";
    string event_time      <- "2011-01-12T023814.440000";
    float  event_magnitude <- 5.0;     // base magnitude injected into stations
    float  event_depth     <- 10.0;
    string event_label     <- "medium";

    // Alert condition: if max detected magnitude >= threshold -> alert
    float  alert_threshold <- 4.5;

    // ── WORKFLOW CONTROL ─────────────────────────────────────────────────────
    int  current_step <- 0;
    int  wait_cycles  <- 0;
    int  delay_steps  <- 40;           // simulation cycles between each BPMN step
    bool finished     <- false;
    int  retry_count  <- 0;
    int  max_retries  <- 3;

    // ── INIT ─────────────────────────────────────────────────────────────────
    init {
        create blockgroup from: blockgroup_file;

        // Build the true LA County geometry so stations + zones respect county boundary
        la_area <- union(blockgroup collect each.shape);

        // Distribute seismic stations inside LA County
        loop i from: 0 to: nb_stations - 1 {
            create seismic_station {
                location   <- any_location_in(la_area);
                station_id <- "ST_" + string(i);
            }
        }

        // Place CentralMonitor at the county centroid
        point la_centroid <- centroid(la_area);
        create centermonitor number: 1 {
            location <- la_centroid;
        }

        // Place Operator slightly east, still within the visible map area
        create human_operator number: 1 {
            location <- la_centroid + {45000, 0};
        }
    }

    // ── MAIN SCENARIO REFLEX ─────────────────────────────────────────────────
    reflex scenario when: not finished {
        wait_cycles <- wait_cycles + 1;
        if (wait_cycles >= delay_steps) {
            wait_cycles <- 0;

            switch current_step {

                // ── STEP 0 : Operator -> Create Mission ──────────────────────
                match 0 {
                    ask one_of(human_operator) { do create_mission; }
                    current_step <- 1;
                }

                // ── STEP 1 : CentralMonitor -> Decompose Mission ─────────────
                match 1 {
                    ask one_of(centermonitor) { do decompose_mission; }
                    current_step <- 2;
                }

                // ── STEP 2 : CentralMonitor -> Allocate / Assign Sub-Missions ─
                match 2 {
                    ask one_of(centermonitor) { do assign_sub_missions; }
                    current_step <- 3;
                }

                // ── STEP 3 : SeismicStations -> Accept Mission + Transmit Data ─
                match 3 {
                    ask seismic_station where (each.assigned_area >= 0) {
                        do accept_mission;
                    }
                    ask seismic_station where (each.assigned_area >= 0) {
                        do transmit_data;
                    }
                    current_step <- 4;
                }

                // ── STEP 4 : CentralMonitor -> Aggregate Data ────────────────
                match 4 {
                    ask one_of(centermonitor) { do aggregate_data; }
                    current_step <- 5;
                }

                // ── STEP 5 : CentralMonitor -> Analyse Data + Decision Gateway ─
                match 5 {
                    centermonitor cm <- one_of(centermonitor);
                    ask cm { do analyze_data; }

                    if (cm.condition_met) {
                        // Condition Met -> Send Alert
                        write "[Gateway] Condition MET -> proceeding to Send Alert.";
                        current_step <- 6;

                    } else {
                        // Condition NOT Met -> Re-adapt Mission (feedback loop)
                        retry_count <- retry_count + 1;
                        write "[Gateway] Condition NOT met - retry " +
                              string(retry_count) + "/" + string(max_retries);

                        if (retry_count >= max_retries) {
                            write "[Simulation] Max retries reached. Ending simulation.";
                            ask one_of(human_operator) { status <- "Mission failed"; }
                            finished <- true;
                        } else {
                            // Relax threshold and re-adapt
                            alert_threshold <- alert_threshold - 0.5;
                            ask one_of(human_operator) { do re_adapt_mission; }

                            // Reset station and monitor state for the next attempt
                            ask seismic_station {
                                has_mission        <- false;
                                data_transmitted   <- false;
                                measured_magnitude <- 0.0;
                                status             <- "Idle";
                            }
                            ask cm {
                                readings_count           <- 0;
                                aggregated_max_magnitude <- 0.0;
                                aggregated_avg_magnitude <- 0.0;
                            }
                            current_step <- 2;  // loop back to Assign Sub-Missions
                        }
                    }
                }

                // ── STEP 6 : CentralMonitor -> Send the Alert ────────────────
                match 6 {
                    ask one_of(centermonitor) { do send_alert; }
                    current_step <- 7;
                }

                // ── STEP 7 : Operator -> Acknowledge Alert (end event) ────────
                match 7 {
                    ask one_of(human_operator) { do acknowledge_alert; }
                    finished <- true;
                }
            }
        }
    }
}

// ── SPECIES : blockgroup ─────────────────────────────────────────────────────
species blockgroup {
    aspect default {
        draw shape color: rgb(220, 220, 220) border: #black;
    }
}

// ── SPECIES : sub_area ───────────────────────────────────────────────────────
//   Instances are created dynamically by CentralMonitor.decompose_mission.
//   Each zone is the intersection of one grid cell with la_area.
species sub_area {
    int    area_id       <- 0;
    string area_name     <- "";
    rgb    area_color    <- #gray;
    int    station_count <- 0;

    aspect default {
        // Semi-transparent fill so blockgroup borders remain visible beneath
        draw shape
             color: rgb(area_color.red, area_color.green, area_color.blue, 55)
             border: area_color
             width: 2;
        draw area_name
             at:    centroid(shape)
             color: area_color
             font:  font("Arial", 13, #bold);
    }
}

// ── SPECIES : seismic_station ────────────────────────────────────────────────
species seismic_station {

    string station_id         <- "";
    int    assigned_area      <- -1;   // zone index assigned by CentralMonitor; -1 = unassigned
    bool   has_mission        <- false;
    bool   data_transmitted   <- false;
    float  measured_magnitude <- 0.0;
    string status             <- "Idle";

    // STEP 3a - Accept Sub-Mission
    action accept_mission {
        has_mission <- true;
        status      <- "Mission: Zone-" + string(assigned_area);
        write "  [" + station_id + "] Accept sub-mission -> Zone-" + string(assigned_area);
    }

    // STEP 3b - Transmit Data to CentralMonitor
    //   Simulates a seismic reading: base event_magnitude +/- small noise
    action transmit_data {
        measured_magnitude <- event_magnitude + (rnd(20) - 10) / 10.0;
        data_transmitted   <- true;
        status             <- "Data sent";
        write "  [" + station_id + "] Transmit mag=" +
              string(measured_magnitude with_precision 2) +
              "  (Zone-" + string(assigned_area) + ")";
    }

    aspect default {
        rgb   col <- data_transmitted ? rgb(210, 50,  50)
                     : (has_mission   ? rgb(230, 210, 30)
                                      : rgb(200, 150, 50));
        float sz  <- data_transmitted ? 950.0 : 650.0;
        draw circle(sz) color: col border: #black;
    }
}

// ── SPECIES : centermonitor ──────────────────────────────────────────────────
species centermonitor {

    string status                   <- "Waiting for mission";
    bool   condition_met            <- false;
    string generated_alert          <- "";
    int    readings_count           <- 0;
    float  aggregated_max_magnitude <- 0.0;
    float  aggregated_avg_magnitude <- 0.0;

    // STEP 1 - Decompose Mission
    //   Divides the simulation world into an nb_cols x nb_rows grid,
    //   intersects each cell with la_area to obtain the true zone shapes.
    action decompose_mission {
        status <- "Decomposing mission";
        write "STEP 1 [CentralMonitor] Decomposing mission into sub-areas...";

        float cell_w <- world.shape.width  / nb_cols;
        float cell_h <- world.shape.height / nb_rows;

        list<rgb> palette <- [
            rgb(220, 80,  80),
            rgb(60,  140, 220),
            rgb(60,  190, 90),
            rgb(210, 150, 40),
            rgb(160, 70,  200),
            rgb(50,  200, 200),
            rgb(220, 110, 170),
            rgb(100, 200, 80),
            rgb(80,  80,  210)
        ];

        int idx <- 0;
        loop r from: 0 to: nb_rows - 1 {
            loop c from: 0 to: nb_cols - 1 {
                float x0 <- c * cell_w;
                float y0 <- r * cell_h;
                float x1 <- (c + 1) * cell_w;
                float y1 <- (r + 1) * cell_h;

                geometry cell_geom <- polygon([{x0, y0}, {x1, y0}, {x1, y1}, {x0, y1}]);
                geometry clipped   <- cell_geom inter la_area;

                if (clipped != nil and clipped.area > 0.0) {
                    create sub_area {
                        shape      <- clipped;
                        area_id    <- idx;
                        area_name  <- "Zone-" + string(idx);
                        area_color <- palette[idx mod length(palette)];
                    }
                    idx <- idx + 1;
                }
            }
        }

        write "  -> " + string(length(sub_area)) + " zones created over LA County.";
        status <- "Mission decomposed (" + string(length(sub_area)) + " zones)";
    }

    // STEP 2 - Allocate / Assign Sub-Missions
    //   Each seismic station is assigned to the zone that contains its location.
    action assign_sub_missions {
        status <- "Assigning sub-missions";
        write "STEP 2 [CentralMonitor] Allocating sub-missions to seismic stations...";

        // Reset all prior assignments
        ask seismic_station { assigned_area <- -1; }

        // Point-in-polygon assignment: first matching zone wins
        ask seismic_station {
            loop sa over: list(sub_area) {
                if (assigned_area < 0 and sa.shape covers location) {
                    assigned_area <- sa.area_id;
                }
            }
        }

        // Record station count per zone for display/logging
        ask sub_area {
            station_count <- length(seismic_station where (each.assigned_area = area_id));
            write "  Zone-" + string(area_id) + " (" + area_name + ")" +
                  " -> " + string(station_count) + " stations assigned.";
        }

        int total <- length(seismic_station where (each.assigned_area >= 0));
        write "  -> Total: " + string(total) + " / " + string(nb_stations) +
              " stations assigned across " + string(length(sub_area)) + " zones.";
        status <- "Sub-missions assigned";
    }

    // STEP 4 - Aggregate Data
    //   Pulls measured_magnitude from all stations that have transmitted.
    action aggregate_data {
        status <- "Aggregating data";
        list<seismic_station> reporters <- seismic_station where (each.data_transmitted);
        readings_count <- length(reporters);

        write "STEP 4 [CentralMonitor] Aggregating seismic data from " +
              string(readings_count) + " stations...";

        if (readings_count > 0) {
            list<float> mags         <- reporters collect each.measured_magnitude;
            aggregated_max_magnitude <- max(mags);
            aggregated_avg_magnitude <- mean(mags);
        }

        write "  -> Max magnitude = " + string(aggregated_max_magnitude with_precision 2) +
              "  |  Avg = "          + string(aggregated_avg_magnitude  with_precision 2) +
              "  |  Readings = "     + string(readings_count);
        status <- "Data aggregated (" + string(readings_count) + " readings)";
    }

    // STEP 5 - Analyse Data + Decision Gateway
    action analyze_data {
        status <- "Analysing data";
        write "STEP 5 [CentralMonitor] Analysis -- threshold = " +
              string(alert_threshold with_precision 1) + " ...";

        condition_met <- (aggregated_max_magnitude >= alert_threshold);

        if (condition_met) {
            generated_alert <-
                "EARTHQUAKE ALERT" +
                " | Event="  + event_id +
                " | MaxMag=" + string(aggregated_max_magnitude with_precision 2) +
                " | AvgMag=" + string(aggregated_avg_magnitude  with_precision 2) +
                " | Time="   + event_time;
            write "  -> [CONDITION MET] Alert generated.";
        } else {
            write "  -> [CONDITION NOT MET] Max=" +
                  string(aggregated_max_magnitude with_precision 2) +
                  " < threshold=" + string(alert_threshold with_precision 1);
        }

        status <- condition_met ? "ALERT READY" : "Below threshold";
    }

    // STEP 6 - Send the Alert
    action send_alert {
        status <- "Sending alert";
        write "STEP 6 [CentralMonitor] Sending alert to Operator...";
        ask one_of(human_operator) {
            pending_alert <- myself.generated_alert;
            status        <- "Alert received!";
        }
        write "  -> " + generated_alert;
        status <- "Alert sent";
    }

    aspect default {
        draw square(6000) color: #blue border: #black;
        draw "CentralMonitor"
             at:    location + {0, 9000}
             color: #black
             font:  font("Arial", 14, #bold);
        draw status
             at:    location + {0, -9500}
             color: #darkblue
             font:  font("Arial", 11, #plain);
    }
}

// ── SPECIES : human_operator ─────────────────────────────────────────────────
species human_operator {

    string mission_goal  <- "";
    string pending_alert <- "";
    string status        <- "Idle";

    // STEP 0 - Create Mission
    action create_mission {
        mission_goal <- "Detect earthquake activity across Los Angeles County";
        status       <- "Mission created";
        write "STEP 0 [Operator] Mission created: \"" + mission_goal + "\"";
        ask one_of(centermonitor) { status <- "Mission received"; }
    }

    // Re-adapt Mission (gateway feedback loop: condition not met)
    action re_adapt_mission {
        status <- "Re-adapting mission (retry " + string(retry_count) + ")";
        write "[Operator] Re-adapting mission -- new threshold = " +
              string(alert_threshold with_precision 1) +
              "  (retry " + string(retry_count) + "/" + string(max_retries) + ")";
    }

    // STEP 7 - Acknowledge Alert (end event)
    action acknowledge_alert {
        status <- "Alert ACKNOWLEDGED";
        write "STEP 7 [Operator] Alert acknowledged: " + pending_alert;
    }

    aspect default {
        draw triangle(5500) color: #green border: #black;
        draw "Operator"
             at:    location + {0, 9000}
             color: #black
             font:  font("Arial", 14, #bold);
        draw status
             at:    location + {0, -9500}
             color: rgb(0, 110, 0)
             font:  font("Arial", 11, #plain);
    }
}

// ── EXPERIMENT ───────────────────────────────────────────────────────────────
experiment main type: gui {
    output {
        display map background: #white {
            species blockgroup;
            species sub_area;          // colored zones on top of block groups
            species seismic_station;
            species centermonitor;
            species human_operator;
        }
    }
}