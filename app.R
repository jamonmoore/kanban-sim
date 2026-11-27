library(shiny)
library(ggplot2)
library(tidyverse)
library(hablar)

ui <- fluidPage(
  tags$head(
    tags$style(
      HTML(
        "#sidebar-panel {
          max-width: 50%;
        }"
      )
    ),
    tags$style(
      HTML(
        ".shiny-plot-output svg {  /* Targets the plot area within plotOutput */
          margin: 0;  /* Remove any margins */
          padding: 0; /* Remove any padding */
        }"
      )
    )
  ),
  #div(id = "sidebar-panel",
  titlePanel("The Flow Improvement Simulator"),
  sidebarLayout(
    div(id = "sidebar-panel",
      sidebarPanel(
        sliderInput("wip_limit", "WIP Limit for Started and Validated:", min = 0, max = 10, value = 0, step = 1),
        sliderInput("total_tasks", "Total Stories and Tasks:", min = 0, max = 150, value = 50, step = 5),
        sliderInput("total_features", "Total Features:", min = 0, max = 50, value = 10, step = 1),
        #sliderInput("tasks_per_day", "Stories and Tasks per Day:", min = 1, max = 10, value = 3, step = 1),
        sliderInput("story_points_per_day", "Team Story Points per Day:", min = 1, max = 10, value = 3, step = 1),
        sliderInput("flow_improvement", "Flow Improvement %", min = 0, max = 100, post  = " %", value = 0, step = 5),
        sliderInput("avg_points_per_task", "Avg Points per Story/Task (0 = randomize)", min = 0, max = 8, value = 0, step = 1),
        sliderInput("developers_on_team", "Developers on Team", min = 3, max = 9, value = 7, step = 1),
        #sliderInput("max_swarm_size", "Max Swarm Size", min = 1, max = 4, value = 2, step = 1),
        selectInput("completion_strategy", "Completion Strategy:",
                    c("Individual: Largest Stories" = "ind_largest_stories",
                      "Individual: Priority Stories" = "ind_priority_stories",
                      "Individual: Smallest Stories" = "ind_smallest_stories",
                      "Pair Programming: Largest Stories" = "pp_largest_stories",
                      "Pair Programming: Priority Stories" = "pp_priority_stories",
                      "Pair Programming: Smallest Stories" = "pp_smallest_stories",
                      "Agile Swarming: Largest Stories" = "swarm_largest_stories",
                      "Agile Swarming: Priority Stories" = "swarm_priority_stories",
                      "Agile Swarming: Smallest Stories" = "swarm_smallest_stories",
                      "Feature Swarming: Largest Features" = "swarm_largest_features",
                      "Feature Swarming: Priority Features" = "swarm_priority_features",
                      "Feature Swarming: Smallest Features" = "swarm_smallest_features"), multiple = FALSE),
        
        #selectInput("priority_order", "Task Prioritization:",
        #            c("Starting Stories" = "start_story",
        #              "Finishing Stories" = "finish_story",
        #              "Finishing Features" = "finish_feature"), selected = "finish_story", multiple = FALSE),
        
        selectInput("plot_display", "Flow Load or Flow Time Plots",
                    c("Flow Load Plots" = "area_plot",
                      "Flow Time Plots" = "histogram_plot")),
        h5("Available Actions", style = "font-weight:bold;"),
        actionButton("spend_sp_day", "Spend Story Points"),
        actionButton("spend_sp_all_days", "Spend All/Remaining Days"),
        br(),
        br(),
        #actionButton("next_day", "Next Day"),
        #actionButton("watch_all_days", "All/Remaining Days"),
        #br(),
        #br(),
        actionButton("reset_simulation", "Reset Simulation"),
        br(),
        br(),
        downloadButton("export_simulations", "Export Simulation to CSV"),
        textOutput("results_text"),
        width = 4
      ),
    ),
    mainPanel(
      #h2("Features Status"),
      tags$table(
        tags$tr(
          tags$td(
            h2("Features Status"),          
            colspan = "3"
          ),
        ),
        tags$tr(
          tags$td(
            fluidRow(
              column(4, h3("Features Pending"), h2(textOutput("features_pending")), style="background-color:coral; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(4, h3("Features Implementing"), h2(textOutput("features_started")), style="background-color:skyblue; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(4, h3("Features Completed"), h2(textOutput("features_done")), style="background-color:limegreen; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;")
            ),
            fluidRow(
              column(4, h3("Days to First Feature Done"), h2(textOutput("days_to_first_feature_done")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(4, h3("Median Feature Cycle Time"), h2(textOutput("med_feature_cycle_time")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(4, h3("Median Dev Cycle Time"), h2(textOutput("med_feature_start_to_done_time")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
            ),
            width = "60%"
          ),
          tags$td("", width = "5%"),
          tags$td(
            fluidRow(
              column(12, plotOutput("feature_kanban_plot", width = "100%", height = "350px"))
            ),
            width = "35%"
          )
        ),
        tags$tr(
          tags$td(
            h2("Story/Task Kanban Steps"),          
            colspan = "3"
          ),
        ),
        tags$tr(
          tags$td(
            fluidRow(
              column(3, h3("New"), h2(textOutput("new_tasks")), style="background-color:orange; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;", h5(htmlOutput("new_tasks_per_feature"))),
              column(3, h3("Started"), h2(textOutput("started_tasks")), style="background-color:blue; color: white; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid white;", h5(htmlOutput("started_tasks_per_feature"))),
              column(3, h3("Validated"), h2(textOutput("validated_tasks")), style="background-color:yellow; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;", h5(htmlOutput("validated_tasks_per_feature"))),
              column(3, h3("Done"), h2(textOutput("done_tasks")), style="background-color:green; color: white; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid white;", h5(htmlOutput("done_tasks_per_feature")))
            ),
            fluidRow(
              column(3, h3("Total Days"), h2(textOutput("days_to_date")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(3, h3("Days to All Started"), h2(textOutput("days_to_100_started")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(3, h3("Days to First Done"), h2(textOutput("days_to_first_done")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(3, h3("Days to All Done"), h2(textOutput("days_to_100_done")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;")
            ),
            fluidRow(
              column(3, h3("Story Points Completed"), h2(textOutput("sp_completed")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(3, h3("SPs per Developer per Iteration"), h2(textOutput("sp_per_developer")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(3, h3("Iterations Completed"), h2(textOutput("iterations_needed")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;"),
              column(3, h3("Team Velocity"), h2(textOutput("sp_velocity")), style="background-color:lightgray; padding: 3px; border-radius: 3px 3px 3px; border: 1px solid black;")
            ),
            width = "60%"
          ),
          tags$td("", width = "5%"), #style = "border: 2px solid black;"
          tags$td(
            fluidRow(
              column(12, plotOutput("task_kanban_plot", width = "100%", height = "350px"))
            ),
            width = "35%", 
            valign = "top"
          )
        ),
        tags$tr(
          tags$td(
            fluidRow(
              column(12, h1("     "))
            ),
            colspan = 3
          )
        ),
        tags$tr(
          tags$td(
            fluidRow(
              column(12, div(tableOutput("simulations"), style = "font-size:80%"))
            ),
            colspan = 3
          )
        )
      ),
      width = 10
    )
  )
)

server <- function(input, output, session) {
  kanban <- reactiveValues(
    sim_number = 0,
    new = 10,
    started = 0,
    validated = 0,
    done = 0,
    days_to_date = 0,
    days_to_100_started = 0,
    days_to_first_done = 0,
    days_to_100_done = 0,
    sp_completed = 0,
    sp_per_developer = 0,
    developers_on_team = 7,
    max_swarm_size = 2,
    completion_strategy = "ind_largest_stories",
    iterations_needed = 0,
    sp_velocity = 0,
    wip_limit = 0,
    total_features = 2,
    total_tasks = 10,
    tasks_per_day = NULL,
    story_points_per_day = 1,
    flow_improvement = 0,
    priority_order = NULL, #"finish_story",
    new_tasks_per_feature = "None",
    started_tasks_per_feature = "None",
    validated_tasks_per_feature = "None",
    done_tasks_per_feature = "None",
    features_pending = 0,
    features_started = 0,
    features_done = 0,
    features_days_to_first_done = 0,
    med_feature_cycle_time = 0,
    med_feature_start_to_done_time = 0,
    plot_display = "area_plot",
    results_text = ""
  )
  
  feature_kanban_data <- reactiveVal(NULL)
  kanban_data <- reactiveVal(NULL)
  task_df <- reactiveVal(NULL)
  feature_cycle_times <- reactiveVal(NULL)
  simulations <- reactiveVal(NULL)
  sp_sample <- reactiveVal(NULL)
  
  # Initialize reactiveVal to store the previous multiple
  last_flow_improvement_multiple <- reactiveVal(1)

  # Set initial values for total tasks and New step of Kanban
  observe({
    kanban$new <- input$total_tasks
    output$new_tasks <- renderText({
      kanban$new
    })
    output$new_tasks_per_feature <- renderText({
      kanban$new_tasks_per_feature
    })
  })
  
  run_simulation <- function(task_or_sp) {
    
    # Check if task_df is NULL and create the dataframe if it is
    if(is.null(task_df())) {
      # Create the task dataframe and set it with the tasks based on the total_tasks slider
      
      if (input$avg_points_per_task == 0) {
        # Assign random story points to task_data$Story_Points based on this vector
        story_points <- c(1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 5, 5, 5, 8, 8)
        
        if (is.null(sp_sample())) {
          sp_sample(sample(story_points, size = input$total_tasks, replace = TRUE))
        } else {
          if (length(sp_sample()) != input$total_tasks) {
            sp_sample(sample(story_points, size = input$total_tasks, replace = TRUE))
          }
        }
        
        task_data <- data.frame(
          Task = 1:input$total_tasks,
          Step = rep("New", input$total_tasks),
          Story_Points = sp_sample(),
          Remaining_Points_Started = rep(0, input$total_tasks),  # Initialize the new attributes
          Remaining_Points_Validated = rep(0, input$total_tasks),
          Feature = rep(1:input$total_features, length.out = input$total_tasks),
          Day_Started = rep(NA, input$total_tasks),
          Day_Validated = rep(NA, input$total_tasks),
          Day_Finished = rep(NA, input$total_tasks),
          Assigned_Developers = rep(0, input$total_tasks)
        )        
      } else {
        # Use the input$avg_points_per_task for assigning a consistent number of story points to each task
        task_data <- data.frame(
          Task = 1:input$total_tasks,
          Step = rep("New", input$total_tasks),
          Story_Points = input$avg_points_per_task,
          Remaining_Points_Started = rep(0, input$total_tasks),  # Initialize the new attributes
          Remaining_Points_Validated = rep(0, input$total_tasks),
          Feature = rep(1:input$total_features, length.out = input$total_tasks),
          Day_Started = rep(NA, input$total_tasks),
          Day_Validated = rep(NA, input$total_tasks),
          Day_Finished = rep(NA, input$total_tasks),
          Assigned_Developers = rep(0, input$total_tasks)
        )
      }
      
      task_data$Remaining_Points_Started <- task_data$Story_Points * 0.67  # Half points to Started. We can change this allocation later.
      task_data$Remaining_Points_Validated <- task_data$Story_Points * 0.33  # Half points to Validated. We can change this allocation later.
      
      task_df(task_data)
    }
    
    if (kanban$done < kanban$total_tasks) {

      kanban$days_to_date <- kanban$days_to_date + 1
      
      if (kanban$days_to_date == 1) {
        kanban$sim_number <- kanban$sim_number + 1
      }
      
      days <- kanban$days_to_date
      
      tasks_to_do <- input$tasks_per_day
      sp_to_do <- input$story_points_per_day
      
      kanban$developers_on_team <- input$developers_on_team
      kanban$max_swarm_size <- input$max_swarm_size
      kanban$completion_strategy <- input$completion_strategy
      
      kanban$flow_improvement <- input$flow_improvement
      
      if (task_or_sp == "task") {
        
        flow_improvement <- kanban$flow_improvement
        
        if (flow_improvement > 0) {
          # Check for passing the multiple of flow_improvement
          passed_multiple <- ((flow_improvement * last_flow_improvement_multiple()) > ((kanban$days_to_date - 1) * kanban$tasks_per_day)) &&
            ((flow_improvement * last_flow_improvement_multiple()) <= (kanban$days_to_date * kanban$tasks_per_day))
          
          if (passed_multiple) {
            tasks_to_do <- tasks_to_do + 1
            # Increment the counter only in move_task()
            #last_flow_improvement_multiple(last_flow_improvement_multiple() + 1)
          }
        }
        
        move_task(kanban, task_df)
        for (i in 1:tasks_to_do) {
          update_days_to_100(kanban)
        }
      } else if (task_or_sp == "story_points") {
        
        spend_story_points(kanban, task_df)
        
        for (i in 1:kanban$total_features) {
          update_days_to_100(kanban)
        }
        
      }
      
      #move_task(kanban)
      #update_days_to_100(kanban)
      
      #browser()
      
      # Append new day's data to the existing kanban_data frame
      new_day_data <- data.frame(
        days = rep(kanban$days_to_date, 4),
        count = c(kanban$new, kanban$started, kanban$validated, kanban$done),
        step = c("New", "Started", "Validated", "Done")
      )
      
      if (is.null(kanban_data())) {
        kanban_data(data.frame(days = 0, count = c(input$total_tasks, 0, 0, 0), step = c("New", "Started", "Validated", "Done")))
        #data.frame(days = 0, count = c(input$total_tasks, 0, 0, 0), step = c("New", "Started", "Validated", "Done")))
      }
      
      # Update kanban_data by combining existing data and the new day's data
      updated_data <- rbind(isolate(kanban_data()), new_day_data)
      kanban_data(updated_data)
      
      # Now let's update the Feature Kanban plot
      # Append new day's data to the existing kanban_data frame
      new_day_feature_data <- data.frame(
        days = rep(kanban$days_to_date, 3),
        count = c(kanban$features_pending, kanban$features_started, kanban$features_done),
        stage = c("Pending", "Implementing", "Completed")
      )
      
      if (is.null(feature_kanban_data())) {
        feature_kanban_data(data.frame(days = 0, count = c(input$total_features, 0, 0), stage = c("Pending", "Implementing", "Completed")))
        #data.frame(days = 0, count = c(input$total_tasks, 0, 0, 0), step = c("New", "Started", "Validated", "Done")))
      }
      
      # Update kanban_data by combining existing data and the new day's data
      updated_feature_data <- rbind(isolate(feature_kanban_data()), new_day_feature_data)
      feature_kanban_data(updated_feature_data)
      
      #if (kanban$days_to_date %% 50 == 0) {
      #  browser()
      #}
      
      # Get the completion day for each feature
      completion_days <- task_df() %>%
        group_by(Feature) %>%
        summarise(#Min_Day_Started = ifelse(!is.infinite(min(Day_Started, na.rm = T)), min(Day_Started, na.rm = T), NA),
                  #Max_Day_Finished = ifelse(!is.infinite(max(Day_Finished, na.rm = T)), max(Day_Finished, na.rm = T), NA)) %>% #,
                  Feature_Dev_Start_Day = min(s(Day_Started)),
                  Feature_Completion_Day = max(Day_Finished)) %>%
        ungroup()
      
      # Identify features with completed tasks
      completed_features <- completion_days %>% filter(!is.na(Feature_Completion_Day))
      
      # Calculate the cycle time for completed features
      completed_feature_days <- completion_days %>%
        filter(Feature %in% completed_features$Feature) %>%
        mutate(Feature_Dev_Time = Feature_Completion_Day - Feature_Dev_Start_Day,
               Feature_Cycle_Time = Feature_Completion_Day)
      
      # Calculate the cycle time for incomplete features
      incomplete_features <- completion_days %>% 
        anti_join(completed_features, by = "Feature") %>%
        group_by(Feature) %>%
        mutate(Feature_Dev_Time = ifelse(!is.na(Feature_Dev_Start_Day), (kanban$days_to_date + 1) - Feature_Dev_Start_Day, NA),
               Feature_Cycle_Time = kanban$days_to_date)
      
      # Combine cycle times for incomplete and complete features
      #browser()
      
      updated_feature_cycle_times <- bind_rows(incomplete_features, completed_feature_days)
      feature_cycle_times(updated_feature_cycle_times)
      
      kanban$med_feature_cycle_time <- median(feature_cycle_times()$Feature_Cycle_Time)
      kanban$med_feature_start_to_done_time <- median(feature_cycle_times()$Feature_Dev_Time, na.rm = T)
      
      output$task_kanban_plot <- renderPlot({
        if (kanban$plot_display == "area_plot") {
          generate_task_plot(updated_data, days)
        } else if (kanban$plot_display == "histogram_plot") {
          generate_task_plot(task_df(), days)
        }
      })
      
      output$feature_kanban_plot <- renderPlot({
        if (kanban$plot_display == "area_plot") {
          generate_feature_plot(updated_feature_data, days)
        } else if (kanban$plot_display == "histogram_plot") {
          generate_feature_plot(feature_cycle_times(), days)
        }
      })

    }
  }
  
  observeEvent(input$spend_sp_day, {
  
    run_simulation("story_points")
  
  })
  
  observeEvent(input$spend_sp_all_days, {
  
    while (kanban$done < kanban$total_tasks) {
      
      run_simulation("story_points")
      
    }
    
  })
  
  observeEvent(input$next_day, {
    
    run_simulation("task")
    
  })
  
  observeEvent(input$watch_all_days, {
    
    while (kanban$done < kanban$total_tasks) {
    
        run_simulation("task")

    }
    
  })
  
  observeEvent(input$reset_simulation, {
    
     # Update UI elements or outputs
    #updateSliderInput(session, "wip_limit", min = 0, max = 10, value = 0, step = 1)
    #updateSliderInput(session, "total_tasks", min = 0, max = 150, value = 50, step = 5)
    #updateSliderInput(session, "total_features", min = 0, max = 50, value = 10, step = 1)
    #updateSliderInput(session, "tasks_per_day", min = 1, max = 10, value = 3, step = 1)
    #updateSliderInput(session, "flow_improvement", min = 0, max = 20, value = 0, step = 1)
    
    #browser()
    
    # Reset other variables and data
    kanban$new <- input$total_tasks
    kanban$started <- 0
    kanban$validated <- 0
    kanban$done <- 0
    kanban$days_to_date <- 0
    kanban$days_to_100_started <- 0
    kanban$days_to_first_done <- 0
    kanban$days_to_100_done <- 0
    kanban$sp_completed <- 0
    kanban$sp_per_developer <- 0
    kanban$iterations_needed <- 0
    kanban$sp_velocity <- 0
    kanban$wip_limit <- input$wip_limit
    kanban$total_features <- input$total_features
    kanban$total_tasks <- input$total_tasks
    kanban$tasks_per_day <- input$tasks_per_day
    kanban$story_points_per_day <- input$story_points_per_day
    kanban$flow_improvement <- input$flow_improvement
    kanban$priority_order = input$priority_order
    kanban$results_text = ""
    
    kanban$features_pending <- input$total_features
    kanban$features_started <- 0
    kanban$features_done <- 0
    kanban$features_days_to_first_done <- 0
    kanban$med_feature_cycle_time = 0
    kanban$med_feature_start_to_done_time = 0
    
    feature_str <- ""
    
    for (i in 1:kanban$total_features) {
      feature_str <- paste0(feature_str, "Feature ", i, ": All<br/>")
    }
    
    kanban$new_tasks_per_feature <- feature_str
    kanban$started_tasks_per_feature = "None"
    kanban$validated_tasks_per_feature = "None"
    kanban$done_tasks_per_feature = "None"
    
    output$task_kanban_plot <- renderPlot({
      generate_task_plot(NULL, kanban$days_to_date)
    })
    
    output$feature_kanban_plot <- renderPlot({
      generate_feature_plot(NULL, kanban$days_to_date)
    })
    
    feature_kanban_data(NULL)
    kanban_data(NULL)
    task_df(NULL)
    feature_cycle_times(NULL)
    last_flow_improvement_multiple(1)

  })
  
  observeEvent(input$wip_limit, {
    kanban$wip_limit <- input$wip_limit
  })
  
  observeEvent(input$total_tasks, {
    kanban$total_tasks <- input$total_tasks
  })
  
  observeEvent(input$total_features, {
    kanban$total_features <- input$total_features
    
    feature_str <- ""
    
    for (i in 1:kanban$total_features) {
      feature_str <- paste0(feature_str, "Feature ", i, ": All<br/>")
    }
    
    kanban$new_tasks_per_feature <- feature_str
  })
  
  observeEvent(input$tasks_per_day, {
    kanban$tasks_per_day <- input$tasks_per_day
  })
  
  observeEvent(input$story_points_per_day, {
    kanban$story_points_per_day <- input$story_points_per_day
  })
  
  observeEvent(input$flow_improvement, {
    kanban$flow_improvement <- input$flow_improvement
  })
  
  observeEvent(input$priority_order, {
    kanban$priority_order <- input$priority_order
  })
  
  observeEvent(input$plot_display, {
    kanban$plot_display <- input$plot_display
    
    output$task_kanban_plot <- renderPlot({
      if (input$plot_display == "area_plot") {
        generate_task_plot(kanban_data(), kanban$days_to_date)
      } else if (kanban$plot_display == "histogram_plot") {
        generate_task_plot(task_df(), kanban$days_to_date)
      }
    })
    
    output$feature_kanban_plot <- renderPlot({
      if (input$plot_display == "area_plot") {
        generate_feature_plot(feature_kanban_data(), kanban$days_to_date)
      } else if (kanban$plot_display == "histogram_plot") {
        generate_feature_plot(feature_cycle_times(), kanban$days_to_date)
      }
    })
  })
  
  #move_task <- function(kanban) {
  
  #  if (kanban$done < kanban$total_tasks) {
  
  #    if ((kanban$started < kanban$wip_limit) & kanban$new != 0) {
  #      kanban$started <- kanban$started + 1
  #      kanban$new <- kanban$new - 1
  #    } else if ((kanban$validated < kanban$wip_limit) & kanban$started != 0) {
  #      kanban$validated <- kanban$validated + 1
  #      kanban$started <- kanban$started - 1
  #    } else {
  #      kanban$done <- kanban$done + 1
  #      kanban$validated <- kanban$validated - 1
  #    }
  #  }
  #}
  
  assign_developers <- function(kanban, task_df) {
    
    local_task_df <- task_df()
    
    # Step 1: Release developers from tasks in the Done step
    local_task_df$Assigned_Developers[local_task_df$Step == "Done"] <- 0
    
    # Step 2: Count the number of developers already assigned to tasks not in the Done step
    developers_assigned_not_done <- sum(local_task_df$Assigned_Developers != 0 & local_task_df$Step != "Done")
    
    # Step 3: Assign the difference between kanban$developers_in_team and developers_assigned_not_done
    #         to the next tasks in the New step based on the existing sort order
    local_task_df$fStep <- factor(local_task_df$Step, levels = c("Validated", "Started", "New", "Done"))
    
    if (kanban$completion_strategy == "ind_largest_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep, desc(Story_Points))
      
      kanban$max_swarm_size = 1
    } else if (kanban$completion_strategy == "ind_priority_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep)
      
      kanban$max_swarm_size = 1
    } else if (kanban$completion_strategy == "ind_smallest_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep, Story_Points)
      
      kanban$max_swarm_size = 1
    } else if (kanban$completion_strategy == "pp_largest_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep, desc(Story_Points))
      
      kanban$max_swarm_size = 2
    } else if (kanban$completion_strategy == "pp_priority_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep)
      
      kanban$max_swarm_size = 2
    } else if (kanban$completion_strategy == "pp_smallest_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep, Story_Points)
      
      kanban$max_swarm_size = 2
    } else if (kanban$completion_strategy == "swarm_largest_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep, desc(Story_Points))
      
      kanban$max_swarm_size = 3
    } else if (kanban$completion_strategy == "swarm_priority_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep)
      
      kanban$max_swarm_size = 3
    } else if (kanban$completion_strategy == "swarm_smallest_stories") {
      local_task_df <- local_task_df %>%
        arrange(desc(Assigned_Developers), fStep, Story_Points)
      
      kanban$max_swarm_size = 3
    } else if (kanban$completion_strategy == "swarm_largest_features") {
      largest_features <- local_task_df %>%
        group_by(Feature) %>%
        summarise(Total_Story_Points = sum(Story_Points))
      
      local_task_df <- local_task_df %>%
        left_join(largest_features, by = c("Feature")) %>%
        arrange(desc(Assigned_Developers), fStep, desc(Total_Story_Points), Feature) %>%
        select(-c("Total_Story_Points"))
      
      kanban$max_swarm_size = 3
    } else if (kanban$completion_strategy == "swarm_priority_features") {
      largest_features <- local_task_df %>%
        group_by(Feature) %>%
        summarise(Total_Story_Points = sum(Story_Points))
      
      local_task_df <- local_task_df %>%
        left_join(largest_features, by = c("Feature")) %>%
        arrange(desc(Assigned_Developers), fStep, Feature) %>%
        select(-c("Total_Story_Points"))
      
      kanban$max_swarm_size = 3
    } else if (kanban$completion_strategy == "swarm_smallest_features") {
      smallest_features <- local_task_df %>%
        group_by(Feature) %>%
        summarise(Total_Story_Points = sum(Story_Points))
      
      local_task_df <- local_task_df %>%
        left_join(smallest_features, by = c("Feature")) %>%
        arrange(desc(Assigned_Developers), fStep, Total_Story_Points, Feature) %>%
        select(-c("Total_Story_Points"))
      
      kanban$max_swarm_size = 3
    }
    
    new_tasks_to_assign <- local_task_df$Step == "New" & local_task_df$Assigned_Developers == 0
    
    if (developers_assigned_not_done < kanban$developers_on_team) {
      # Sort tasks in the New step based on the existing order in task_df
      sorted_new_tasks <- order(new_tasks_to_assign, decreasing = TRUE)
      
      # Identify available developers based on the difference
      available_developers <- kanban$developers_on_team - developers_assigned_not_done
      
      developers_remaining <- available_developers
      
      #browser()
      
      # Assign developers to the next available tasks in the New step
      for (i in 1:available_developers) {
        task_index <- sorted_new_tasks[i] #which(sorted_new_tasks == TRUE)[i]
        
        #browser()
        if (developers_remaining >= kanban$max_swarm_size) {
          if (kanban$max_swarm_size == 4 & local_task_df$Story_Points[task_index] == 8) {
            local_task_df$Assigned_Developers[task_index] <- kanban$max_swarm_size
            developers_remaining <- developers_remaining - kanban$max_swarm_size
          } else if (kanban$max_swarm_size == 4 & local_task_df$Story_Points[task_index] == 5) {
            local_task_df$Assigned_Developers[task_index] <- 3
            developers_remaining <- developers_remaining - 3
          } else if (kanban$max_swarm_size == 3 & local_task_df$Story_Points[task_index] %in% c(5, 8)) {
            local_task_df$Assigned_Developers[task_index] <- kanban$max_swarm_size
            developers_remaining <- developers_remaining - kanban$max_swarm_size
          } else if (kanban$max_swarm_size %in% c(3, 4) & local_task_df$Story_Points[task_index] %in% c(1, 2, 3)) {
            local_task_df$Assigned_Developers[task_index] <- 2
            developers_remaining <- developers_remaining - 2
          } else {
            local_task_df$Assigned_Developers[task_index] <- kanban$max_swarm_size
            developers_remaining <- developers_remaining - kanban$max_swarm_size
          }
        } else {
          local_task_df$Assigned_Developers[task_index] <- developers_remaining
          break
        }
      }
    }
    
    # Step 4: Ensure the sum of task_df$Assigned_Developer == kanban$developers_in_team
    while (sum(local_task_df$Assigned_Developers != 0) > kanban$developers_on_team) {
      # Identify tasks with the highest assigned developers and reset them
      max_developer_task <- which.max(task_df$Assigned_Developer)
      local_task_df$Assigned_Developers[max_developer_task] <- 0
    }
    
    # Update the task data
    task_df(local_task_df)
    
  }
  
  spend_story_points <- function(kanban, task_df) {
    
    if (kanban$done < kanban$total_tasks) {
      
      assign_developers(kanban, task_df)
      
      local_task_df <- task_df()
      
      local_task_df$Moved_Today <- FALSE
      
      # flow_improvement <- kanban$flow_improvement

      if (kanban$flow_improvement > 0) {
        
        #browser()
        # Calculate the number of additional story points based on flow improvement %
        improvement_story_points <- round(sum(local_task_df$Story_Points) * (kanban$flow_improvement / 100), 0)
        every_story_points <- round(sum(local_task_df$Story_Points) / (sum(local_task_df$Story_Points) * (kanban$flow_improvement / 100)), 1)
        next_story_points <- every_story_points + ifelse(last_flow_improvement_multiple() == 1, 0, last_flow_improvement_multiple())
        
        # Check for passing the multiple of flow_improvement in terms of story points
        passed_multiple <- (next_story_points > last_flow_improvement_multiple()) &&
          (next_story_points <= (kanban$days_to_date * kanban$story_points_per_day))
        
        if (passed_multiple) {
          # Update story_points_to_spend based on additional_story_points
          story_points_to_spend <- round(kanban$story_points_per_day + (kanban$story_points_per_day / every_story_points), 0)
          last_flow_improvement_multiple(kanban$story_points_per_day * kanban$days_to_date)
        } else {
          story_points_to_spend <- kanban$story_points_per_day
        }
      } else {
        story_points_to_spend <- kanban$story_points_per_day
      }
      
      sp_per_developer <- story_points_to_spend / kanban$developers_on_team
      
      local_task_df$SP_Limit_Today <- sp_per_developer * local_task_df$Assigned_Developers
      
      wip_limit <- ifelse(kanban$wip_limit == 0, 1000, kanban$wip_limit)
      
      #local_task_df$fStep <- factor(local_task_df$Step, levels = c("New", "Started", "Validated", "Done"))
      
      #local_task_df <- local_task_df %>%
      #  arrange(desc(Assigned_Developers), desc(Story_Points), fStep)
      
      #browser()
      
      for (task in 1:nrow(local_task_df)) {
        
        # Check if the task was already moved today and spend story points
        if (!local_task_df$Moved_Today[task] & local_task_df$Assigned_Developers[task] > 0 & story_points_to_spend > 0) {
          remaining_points_started <- local_task_df$Remaining_Points_Started[task]
          remaining_points_validated <- local_task_df$Remaining_Points_Validated[task]
          developer_points_allowed <- round(local_task_df$SP_Limit_Today[task], 2)
          
          if (local_task_df$Step[task] == "New") {
            # Update kanban$new and kanban$started
            kanban$new <- kanban$new - 1
            kanban$started <- kanban$started + 1
            
            task_points_to_spend <- min(developer_points_allowed, remaining_points_started)
            
            local_task_df$Remaining_Points_Started[task] <- max(0, remaining_points_started - task_points_to_spend) #story_points_to_spend
            story_points_to_spend <- max(0, story_points_to_spend - min(remaining_points_started, task_points_to_spend))
            
            local_task_df$Day_Started[task] <- kanban$days_to_date
            local_task_df$Step[task] <- "Started"
            
            # If all story points are spent, move to the next step
            if (local_task_df$Remaining_Points_Started[task] == 0) {
              kanban$started <- kanban$started - 1
              kanban$validated <- kanban$validated + 1
              
              local_task_df$Day_Validated[task] <- kanban$days_to_date
              local_task_df$Step[task] <- "Validated"
            }
            
            local_task_df$Moved_Today[task] <- TRUE
            
          } else if (local_task_df$Step[task] == "Started" && remaining_points_started > 0) {
            # Update kanban$started and kanban$validated

            task_points_to_spend <- min(developer_points_allowed, remaining_points_started)
            
            local_task_df$Remaining_Points_Started[task] <- max(0, remaining_points_started - task_points_to_spend) #story_points_to_spend
            story_points_to_spend <- max(0, story_points_to_spend - min(remaining_points_started, task_points_to_spend))
            
            # If all story points are spent, move to the next step
            if (local_task_df$Remaining_Points_Started[task] == 0) {
              kanban$started <- kanban$started - 1
              kanban$validated <- kanban$validated + 1
              
              local_task_df$Day_Validated[task] <- kanban$days_to_date
              local_task_df$Step[task] <- "Validated"
              
              if (task_points_to_spend > remaining_points_started) {
                task_points_to_spend <- task_points_to_spend - remaining_points_started
                
                local_task_df$Remaining_Points_Validated[task] <- max(0, remaining_points_validated - task_points_to_spend) #story_points_to_spend
                story_points_to_spend <- max(0, story_points_to_spend - min(remaining_points_validated, task_points_to_spend))
              }
            }
            
            local_task_df$Moved_Today[task] <- TRUE
            
          } else if (local_task_df$Step[task] == "Validated" && remaining_points_validated > 0) {

            task_points_to_spend <- min(developer_points_allowed, remaining_points_validated)
            
            local_task_df$Remaining_Points_Validated[task] <- max(0, remaining_points_validated - task_points_to_spend) #story_points_to_spend
            story_points_to_spend <- max(0, story_points_to_spend - min(remaining_points_validated, task_points_to_spend))
            
            # If all story points are spent, move to the next step
            if (local_task_df$Remaining_Points_Validated[task] == 0) {
              # Update kanban$validated and kanban$done
              kanban$validated <- kanban$validated - 1
              kanban$done <- kanban$done + 1
            
              local_task_df$Day_Finished[task] <- kanban$days_to_date
              local_task_df$Step[task] <- "Done"
            }
              
            local_task_df$Moved_Today[task] <- TRUE
          }
        }
      }
      
      local_task_df <- local_task_df %>% 
        select(-c(Moved_Today, SP_Limit_Today)) %>%
        arrange(Feature)
      
      # Update the task count for each feature and step
      for (step in c("New", "Started", "Validated", "Done")) {  
        
        task_str <- ""
        
        for (feature in unique(local_task_df$Feature)) {
          task_count <- sum(local_task_df$Step == step & local_task_df$Feature == feature)
          
          # Output to the text outputs
          output_id <- paste0(tolower(step), "_tasks_per_feature")
          task_str <- paste0(task_str, "Feature ", feature, ": ", task_count, ifelse(task_count == 1, " task", " tasks"))
          if (feature != max(local_task_df$Feature)) {
            task_str <- HTML(paste0(task_str, "<br/>"))
          }
          
        }
        
        kanban[[output_id]] <- task_str
        
      }
      
      # Update the task data
      task_df(local_task_df)
    }
    
  }
  
  
  move_task <- function(kanban, task_df) {
    
    if (kanban$done < kanban$total_tasks) {
      
      local_task_df <- task_df()
      
      local_task_df$Moved_Today <- FALSE
      
      local_task_df$fStep <- factor(local_task_df$Step, levels = c("Validated", "Started", "New", "Done"))
      
      #browser()
      
      tasks_to_do <- input$tasks_per_day
      flow_improvement <- kanban$flow_improvement
      
      wip_limit <- ifelse(kanban$wip_limit == 0, 1000, kanban$wip_limit)
      
      if (flow_improvement > 0) {
        # Check for passing the multiple of flow_improvement
        passed_multiple <- ((flow_improvement * last_flow_improvement_multiple()) > ((kanban$days_to_date - 1) * kanban$tasks_per_day)) &&
          ((flow_improvement * last_flow_improvement_multiple()) <= (kanban$days_to_date * kanban$tasks_per_day))
        
        if (passed_multiple) {
          tasks_to_do <- tasks_to_do + 1
          # Increment the counter only in move_task()
          last_flow_improvement_multiple(last_flow_improvement_multiple() + 1)
        }
        
      }
      
      for (i in 1:tasks_to_do) {
        
        if (input$priority_order %in% c("finish_feature", "finish_story")) {
          
          if (input$priority_order == "finish_feature") {
            local_task_df <- local_task_df %>% arrange(Feature, fStep, Task)
          }
          
          if (length(local_task_df$Task[local_task_df$Step == "Validated" & local_task_df$Moved_Today == FALSE]) > 0) {
            eligible_tasks <- local_task_df$Task[local_task_df$Step == "Validated"]
            task_to_move <- eligible_tasks[1]
            
            kanban$done <- kanban$done + 1
            kanban$validated <- kanban$validated - 1
            local_task_df$Step[local_task_df$Task == task_to_move] <- "Done"  # Change the step for the task moved
            local_task_df$Moved_Today[local_task_df$Task == task_to_move] <- TRUE
            local_task_df$Day_Finished[local_task_df$Task == task_to_move] <- kanban$days_to_date
          } else if ((length(local_task_df$Task[local_task_df$Step == "Validated" & local_task_df$Moved_Today == FALSE]) < wip_limit) && length(local_task_df$Task[local_task_df$Step == "Started" & local_task_df$Moved_Today == FALSE]) != 0) {
            eligible_tasks <- local_task_df$Task[local_task_df$Step == "Started"]
            task_to_move <- eligible_tasks[1]
            
            kanban$validated <- kanban$validated + 1
            kanban$started <- kanban$started - 1
            local_task_df$Step[local_task_df$Task == task_to_move] <- "Validated"  # Change the step for the task moved
            local_task_df$Moved_Today[local_task_df$Task == task_to_move] <- TRUE
            local_task_df$Day_Validated[local_task_df$Task == task_to_move] <- kanban$days_to_date
          } else if ((length(local_task_df$Task[local_task_df$Step == "Started" & local_task_df$Moved_Today == FALSE]) < wip_limit) && length(local_task_df$Task[local_task_df$Step == "New" & local_task_df$Moved_Today == FALSE]) != 0) { 
            eligible_tasks <- local_task_df$Task[local_task_df$Step == "New"]
            task_to_move <- eligible_tasks[1]
            
            kanban$started <- kanban$started + 1
            kanban$new <- kanban$new - 1
            local_task_df$Step[local_task_df$Task == task_to_move] <- "Started"  # Change the step for the task moved
            local_task_df$Moved_Today[local_task_df$Task == task_to_move] <- TRUE
            local_task_df$Day_Started[local_task_df$Task == task_to_move] <- kanban$days_to_date
          } else {
            kanban$results_text <- paste(kanban$results_text, "Can't move anything: Task ", i, " on Day: ", kanban$days_to_date)
          }
          
        } else if (input$priority_order == "start_story") {
          
          if ((length(local_task_df$Task[local_task_df$Step == "Started" & local_task_df$Moved_Today == FALSE]) < wip_limit) && length(local_task_df$Task[local_task_df$Step == "New" & local_task_df$Moved_Today == FALSE]) != 0) { 
            eligible_tasks <- local_task_df$Task[local_task_df$Step == "New"]
            task_to_move <- eligible_tasks[1]
            
            kanban$started <- kanban$started + 1
            kanban$new <- kanban$new - 1
            local_task_df$Step[local_task_df$Task == task_to_move] <- "Started"  # Change the step for the task moved
            local_task_df$Moved_Today[local_task_df$Task == task_to_move] <- TRUE
            local_task_df$Day_Started[local_task_df$Task == task_to_move] <- kanban$days_to_date
          } else if ((length(local_task_df$Task[local_task_df$Step == "Validated" & local_task_df$Moved_Today == FALSE]) < wip_limit) && length(local_task_df$Task[local_task_df$Step == "Started" & local_task_df$Moved_Today == FALSE]) != 0) {
            eligible_tasks <- local_task_df$Task[local_task_df$Step == "Started"]
            task_to_move <- eligible_tasks[1]
            
            kanban$validated <- kanban$validated + 1
            kanban$started <- kanban$started - 1
            local_task_df$Step[local_task_df$Task == task_to_move] <- "Validated"  # Change the step for the task moved
            local_task_df$Moved_Today[local_task_df$Task == task_to_move] <- TRUE
            local_task_df$Day_Validated[local_task_df$Task == task_to_move] <- kanban$days_to_date
          } else if (length(local_task_df$Task[local_task_df$Step == "Validated" & local_task_df$Moved_Today == FALSE]) > 0) {
            eligible_tasks <- local_task_df$Task[local_task_df$Step == "Validated"]
            task_to_move <- eligible_tasks[1]
            
            kanban$done <- kanban$done + 1
            kanban$validated <- kanban$validated - 1
            local_task_df$Step[local_task_df$Task == task_to_move] <- "Done"  # Change the step for the task moved
            local_task_df$Moved_Today[local_task_df$Task == task_to_move] <- TRUE
            local_task_df$Day_Finished[local_task_df$Task == task_to_move] <- kanban$days_to_date
          } else {
            output$results_text <- paste(output$results_text, "Can't move anything: Task ", i, " on Day: ", kanban$days_to_date)
          }
          
        }
      
      }
      
      # Update the task count for each feature and step
      for (step in c("New", "Started", "Validated", "Done")) {  
        
        task_str <- ""
        
        for (feature in unique(local_task_df$Feature)) {
          task_count <- sum(local_task_df$Step == step & local_task_df$Feature == feature)
          
          # Output to the text outputs
          output_id <- paste0(tolower(step), "_tasks_per_feature")
          task_str <- paste0(task_str, "Feature ", feature, ": ", task_count, ifelse(task_count == 1, " task", " tasks"))
          if (feature != max(local_task_df$Feature)) {
            task_str <- HTML(paste0(task_str, "<br/>"))
          }
          
        }
        
        kanban[[output_id]] <- task_str
        
      }
      
      local_task_df <- local_task_df %>% select(-c(Moved_Today))
      
      task_df(local_task_df)
      
    }
  }
  
  update_days_to_100 <- function(kanban) {
    
    if (kanban$new == 0 && kanban$days_to_100_started == 0) {
      kanban$days_to_100_started <- kanban$days_to_date
    }
    
    if (kanban$done > 0 && kanban$days_to_first_done == 0) {
      kanban$days_to_first_done <- kanban$days_to_date
    }
    
    if (kanban$done == kanban$total_tasks && kanban$days_to_100_done == 0) {
      kanban$days_to_100_done <- kanban$days_to_date
    }
    
    if (input$avg_points_per_task > 0) {
      kanban$sp_completed <- kanban$done * input$avg_points_per_task
    } else {
      kanban$sp_completed <- sum(task_df()$Story_Points[task_df()$Step == "Done"])
    }
    kanban$sp_per_developer <- round(kanban$sp_completed / input$developers_on_team / (kanban$days_to_date / 10), 1)
    kanban$iterations_needed <- round(kanban$days_to_date / 10, 1)
    kanban$sp_velocity <- round(kanban$sp_completed / kanban$iterations_needed, 0)
    
    if (!is.null(task_df())) {
      unique_features <- unique(task_df()$Feature)
      
      kanban$features_pending <- sum(
        sapply(unique_features, function(feature) {
          all(task_df()$Step[task_df()$Feature == feature] == "New")
        })
      )
      
      # Features done count
      kanban$features_done <- sum(
        sapply(unique_features, function(feature) {
          all(task_df()$Step[task_df()$Feature == feature] == "Done")
        })
      )
      
      # Features started count
      kanban$features_started <- kanban$total_features - (kanban$features_pending + kanban$features_done)

      # Determine if it's the first time a feature is done and update days to first feature done
      if (kanban$features_days_to_first_done == 0) {
        first_feature_done <- which(sapply(unique_features, function(feature) {
          all(task_df()$Step[task_df()$Feature == feature] == "Done")
        }))
        
        if (length(first_feature_done) > 0) {
          kanban$features_days_to_first_done <- kanban$days_to_date
        }
      }
      
    } else {
      unique_features <- input$total_features
      
      kanban$features_pending <- unique_features
      kanban$features_started <- 0
      kanban$features_done <- 0
      kanban$days_to_first_feature_done = "Not reached"
    }
  
  }
  
  # Function to generate area plot
  generate_task_plot <- function(df, days) {
    
    if (is.null(df) | days == 0) {
      return(NULL)
    }
    
    roundUp <- function(n) {
      x <- ifelse(round(days / 5, 0) * 5 < days, (round(days / 5, 0) * 5) + 5, (round(days / 5, 0) * 5))
      
      return(x)
    }
    
    if (kanban$plot_display == "area_plot") {
      df$fstep <- factor(df$step, c("New", "Started", "Validated", "Done"))
      
      ggplot(df, aes(x = days, fill = fstep)) +
        geom_area(aes(y = count), position = "stack") +
        labs(title = "Flow Load | Kanban Task Distribution Over Time",
             x = "Number of Days", y = "Stories/Tasks", fill = "Story/Task Step") +
        #scale_x_continuous(breaks = seq(from = 1, to = max(kanban_data$days), by = 10)) +
        scale_fill_manual(values = c("orange", "blue", "yellow", "darkgreen")) + # Adjust colors as needed
        theme_minimal() +
        theme(plot.title = element_text(size = 16),
              plot.margin=unit(c(.2,.5,.2,.2),"cm"))
              #plot.margin = margin(0, 0, 0, 0))
    } else if (kanban$plot_display == "histogram_plot") {

      df <- df %>% filter(Step == "Done")
      
      if (nrow(df) == 0) {
        return(NULL)
      }
      
      df <- df %>% select(-c(fStep))
      df$fStep <- factor(df$Step, c("New", "Started", "Validated", "Done"))
      
      p <- ggplot(df, aes(x = Day_Finished)) +
        geom_bar(fill = "darkgreen", width = 0.75) +
        labs(title = "Flow Time | Story/Task Cycle Times", subtitle = paste0("Median Story/Task Cycle Time (Done): ", round(median(df$Day_Finished),1), " days"),
             x = "Number of Days", y = "Stories/Tasks", fill = "Story/Task Step")
      
      #browser()
      
      #if (max(df$Day_Finished)/kanban$tasks_per_day >= 2) {
      min_val <- min(df$Day_Finished)
      max_val <- max(df$Day_Finished)
      
      if (days %% 5 == 0) {
        max_val <- max_val + 5
        
        p <- p + scale_x_continuous(breaks = seq(0, max_val, by = 10), minor_breaks = seq(0, max_val, by = 5), limits=c(0, max_val), expand = c(0, 0))
      } else {
        p <- p + scale_x_continuous(breaks = seq(0, roundUp(max_val), by = 10), minor_breaks = seq(0, roundUp(max_val), by = 5), limits=c(0, roundUp(max_val)), expand = c(0, 0))
      }
      #p <- p + scale_x_continuous(breaks = seq(0, roundUp(max_val), by = 5), limits=c(0, roundUp(max_val)), expand = c(0, 0))
      #p <- p + scale_y_continuous(expand = c(0, 0))
      #}
      
      p <- p + theme_minimal() + 
                theme(plot.title = element_text(size = 16),
                      plot.margin=unit(c(.2,.5,.2,.2),"cm"))
                      #plot.margin = margin(0, 0, 0, 0))
      
      p
    #} else {
    #  return(NULL)
    }
  }
  
  # Function to generate area plot
  generate_feature_plot <- function(df, days) {
    
    if (is.null(df) | days == 0) {
      return(NULL)
    }
    
    roundUp <- function(n) {
      x <- ifelse(round(days / 5, 0) * 5 < days, (round(days / 5, 0) * 5) + 5, (round(days / 5, 0) * 5))
      
      return(x)
    }
    
    if (kanban$plot_display == "area_plot") {    

      df$fstage <- factor(df$stage, c("Pending", "Implementing", "Completed"))
      
      max_days <- roundUp(max(kanban_data()$days))
      
      ggplot(df, aes(x = days, fill = fstage)) +
        geom_area(aes(y = count), position = "stack") +
        labs(title = "Flow Load | Kanban Feature Distribution Over Time",
             x = "Number of Days", y = "Number of Features", fill = "Feature Stage") +
        #scale_x_continuous(breaks = seq(from = 1, to = max_days, by = 10), limits = c(0, max_days)) +
        scale_fill_manual(values = c("coral", "skyblue", "limegreen")) + # Adjust colors as needed
        theme_minimal() +
        theme(plot.title = element_text(size = 16),
              plot.margin=unit(c(.2,.5,.2,.2),"cm"))
              #plot.margin = margin(0, 0, 0, 0))
    } else if (kanban$plot_display == "histogram_plot") {

      #browser()
      
      df <- df %>% filter(!is.na(Feature_Completion_Day))
      
      if (nrow(df) == 0) {
        return(NULL)
      }
      
      max_features_completed <- with(df, table(Feature_Completion_Day))
      max_count <- max(max_features_completed)
      
      p <- ggplot(df, aes(x = Feature_Completion_Day)) +
        geom_bar(fill = "limegreen", width = 0.75, color = "black") +
        labs(title = "Flow Time | Kanban Feature Cycle Times", subtitle = paste0("Median Feature Cycle Time (Completed): ", round(kanban$med_feature_cycle_time,1), " days"),
             x = "Number of Days", y = "Features") +
        scale_y_continuous(breaks = seq(0, max_count, by = 1), limits=c(0, max_count), expand = c(0, 0))
      
      if (length(unique(df$Feature_Completion_Day)) >= 2 & min(df$Feature_Completion_Day) > 5) {
        #min_val <- min(df$Feature_Completion_Day)
        #max_val <- days #max(df$Feature_Completion_Day)
        
        #p <- p + scale_x_continuous(breaks = seq(roundUp(min_val - 5), roundUp(max_val+5), by = 5), limits=c(roundUp(min_val - 5), roundUp(max_val+5)))
        
        
        if (days %% 5 == 0) {

          max_val <- days + 5
          
          p <- p + scale_x_continuous(breaks = seq(0, max_val, by = 10), minor_breaks = seq(0, max_val, by = 5), limits=c(0, max_val), expand = c(0, 0))
        } else {
          p <- p + scale_x_continuous(breaks = seq(0, roundUp(days), by = 10), minor_breaks = seq(0, roundUp(days), by = 5), limits=c(0, roundUp(days)), expand = c(0, 0))
        }
      }
      
      p <- p + theme_minimal() +
                theme(plot.title = element_text(size = 16),
                      plot.margin=unit(c(.2,.5,.2,.2),"cm"))
                      #plot.margin = margin(0, 0, 0, 0))
      
      
      p
      
    #} else {
    #  return(NULL)
    }
    
  }
  
  # Table of selected dataset ----
  output$simulations <- renderTable({
    
    #if (kanban$total_tasks == kanban$done) {
    #  browser()
    #}
    
    if (is.null(simulations()) & kanban$total_tasks != kanban$done) {
      
      return(NULL)
    
    } else if (kanban$total_tasks == kanban$done) {
      # Create the simulations dataframe based on the outcome of the simulation
      if (!is.null(kanban$tasks_per_day)) {
        sim_data <- data.frame(
          Sim_Num = as.integer(kanban$sim_number),
          Features = as.integer(kanban$total_features),
          Tasks = as.integer(kanban$total_tasks),
          Tasks_Day = as.integer(kanban$tasks_per_day),
          Flow_Improvement = round(input$flow_improvement / 100, 2),
          Priority_Order = kanban$priority_order,
          WIP_Limit = as.integer(kanban$wip_limit),
          Days_to_Done = as.integer(kanban$days_to_date),
          First_Feature_Day = as.integer(kanban$features_days_to_first_done),
          Med_FCT = round(kanban$med_feature_cycle_time, 1),
          Med_FDT = round(kanban$med_feature_start_to_done_time, 1),
          First_Story_Day = as.integer(kanban$days_to_first_done),
          Story_Flow_Improvement = as.integer(kanban$flow_improvement),
          SP_Completed = as.integer(kanban$sp_completed),
          Devs = kanban$developers_on_team,
          SP_per_Dev = round(kanban$sp_per_developer, 1)
        )
      } else {
        sim_data <- data.frame(
          Sim_Num = as.integer(kanban$sim_number),
          Features = as.integer(kanban$total_features),
          Tasks = as.integer(kanban$total_tasks),
          Story_Points_Day = as.integer(kanban$story_points_per_day),
          Flow_Improvement = round(input$flow_improvement / 100, 2),
          Completion_Strategy = kanban$completion_strategy,
          WIP_Limit = as.integer(kanban$wip_limit),
          Days_to_Done = as.integer(kanban$days_to_date),
          First_Feature_Day = as.integer(kanban$features_days_to_first_done),
          Med_FCT = round(kanban$med_feature_cycle_time, 1),
          Med_FDT = round(kanban$med_feature_start_to_done_time, 1),
          First_Story_Day = as.integer(kanban$days_to_first_done),
          Story_Flow_Improvement = as.integer(kanban$flow_improvement),
          SP_Completed = as.integer(kanban$sp_completed),
          Devs = kanban$developers_on_team,
          SP_per_Dev = round(kanban$sp_per_developer, 1)
        )
      }
        
      if (is.null(simulations())) {

        simulations(sim_data)
      } else {
        #browser()
        if (as.integer(kanban$sim_number) == nrow(simulations()) + 1) {
          updated_table <- rbind(isolate(simulations()), sim_data)
          simulations(updated_table)
        }
      }
      
      simulations()
      
    } else if (!is.null(simulations()) & kanban$total_tasks != kanban$done) {
      
      #browser()
      
      simulations()
    
    }
    
  })
  
  output$export_simulations <- downloadHandler(
    filename = function() {
      # Use the selected dataset as the suggested file name
      paste0("flow_improvement_simulator.csv")
    },
    content = function(file) {
      # Write the dataset to the `file` that will be downloaded
      
      write.csv(simulations(), file)
    }
  )
  
  output$features_pending <- renderText({
    if (is.null(task_df())) {
      input$total_features
    } else {
      kanban$features_pending
    }
  })
  
  output$features_started <- renderText({
    kanban$features_started
  })
  
  output$features_done <- renderText({
    kanban$features_done
  })
  
  output$days_to_first_feature_done <- renderText({
    if (kanban$features_days_to_first_done > 0) {
      kanban$features_days_to_first_done
    } else {
      "Not reached"
    }
  })
  
  output$med_feature_cycle_time <- renderText({
    round(kanban$med_feature_cycle_time, 1)
  })
  
  output$med_feature_start_to_done_time <- renderText({
    round(kanban$med_feature_start_to_done_time, 1)
  })
  
  output$new_tasks <- renderText({
    kanban$new
  })
  
  output$started_tasks <- renderText({
    kanban$started
  })
  
  output$validated_tasks <- renderText({
    kanban$validated
  })
  
  output$done_tasks <- renderText({
    kanban$done
  })
  
  output$total_tasks <- renderText({
    input$total_tasks
  })
  
  output$new_tasks_per_feature <- renderUI({
    HTML(kanban$new_tasks_per_feature)
  })
  
  output$started_tasks_per_feature <- renderUI({
    HTML(kanban$started_tasks_per_feature)
  })

  output$validated_tasks_per_feature <- renderUI({
    HTML(kanban$validated_tasks_per_feature)
  })

  output$done_tasks_per_feature <- renderUI({
    HTML(kanban$done_tasks_per_feature)
  })
  
  output$days_to_date <- renderText({
    if (kanban$days_to_date > 0) {
      kanban$days_to_date
    } else {
      "0"
    }
  })
  
  output$days_to_100_started <- renderText({
    if (kanban$days_to_100_started > 0) {
      kanban$days_to_100_started
    } else {
      "Not reached"
    }
  })
  
  
  output$days_to_first_done <- renderText({
    if (kanban$days_to_first_done > 0) {
      kanban$days_to_first_done
    } else {
      "Not reached"
    }
  })
  
  output$days_to_100_done <- renderText({
    if (kanban$days_to_100_done > 0) {
      kanban$days_to_100_done
    } else {
      "Not reached"
    }
  })
  
  output$sp_completed <- renderText({
    kanban$sp_completed
  })
  
  output$sp_per_developer <- renderText({
    kanban$sp_per_developer
  })
  
  output$developers_on_team <- renderText({
    kanban$developers_on_team
  })
  
  output$max_swarm_size <- renderText({
    kanban$max_swarm_size
  })
  
  output$completion_strategy <- renderText({
    kanban$completion_strategy
  })
  
  output$iterations_needed <- renderText({
    kanban$iterations_needed
  })
  
  output$sp_velocity <- renderText({
    kanban$sp_velocity
  })
  
  output$results_text <- renderText({
    kanban$results_text
  })
}

shinyApp(ui, server)