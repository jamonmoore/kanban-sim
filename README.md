# Flow Improvement Simulator

An R Shiny app that simulates a Kanban team delivering a backlog of stories and features, so you can see how WIP limits and flow improvements change throughput and cycle time before changing a real process.

## What you can adjust
- WIP limit for Started and Validated work
- Backlog size (stories/tasks and features), team size, and story points per day
- Average points per task (or randomize), and a flow-improvement percentage
- Completion strategy (for example largest stories first vs priority stories first)
- Flow load or flow time views, with CSV export of the simulation

## Why it exists
Flow-metrics conversations are easier when people can play with the levers. The app lets a team or leadership group see why limiting WIP shortens cycle time.

## Run it
```r
install.packages(c("shiny", "ggplot2", "tidyverse", "hablar"))
shiny::runApp()
```

## Notes
Built as a teaching and exploration tool, not a forecast. Inputs are simple assumptions.

## How AI was used
Built iteratively with Claude: I described what I wanted, reviewed the results, and refined it over many rounds. I write R myself, so I also edited and extended the code by hand along the way.
