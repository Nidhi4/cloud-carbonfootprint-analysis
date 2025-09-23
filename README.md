# 🌱 Sustainability AI: Cloud Carbon Footprint Reduction with BigQuery

This project was developed as part of a **BigQuery Hackathon submission**, showcasing how cloud analytics and AI can be applied to one of today’s most urgent challenges: **reducing the carbon footprint of cloud computing**.  

We built a **synthetic dataset** to simulate real-world cloud usage and emissions, then used **BigQuery AI functions** and **BigFrames** to forecast, interpret, and optimize carbon emissions alongside financial costs.  

---

## Why This Project?  

Cloud computing powers innovation worldwide, but it also has a significant **carbon footprint**. As workloads scale across services and regions, organizations need better tools to:  

- **Forecast** emissions at scale  
- **Interpret** drivers of carbon usage  
- **Plan what-if scenarios** (growth, workload shifts, policies)  
- **Balance costs and sustainability goals**  

This project demonstrates how **BigQuery** can serve as both the analytics engine and the AI-powered sustainability platform — all inside SQL and Python notebooks.  

---

## Project Structure  

The project consists of **two notebooks**:  

### 1. Sustainability AI: Forecasting Carbon Footprint 🌱  
- Forecasts emissions with **AI.FORECAST**  
- Generates plain-language insights with **AI.GENERATE**  
- Runs scenario planning (growth, workload rebalancing, carbon taxes)  
- Builds a sustainability index  
- Uses **AI Extractors** for fact-checking and structured insights  

📌 *Outcome: Shows how to forecast and explain cloud carbon emissions directly in BigQuery.*  

---

### 2. Sustainability AI: Optimizing Cost & Carbon 💰🌱  
- Combines cost and emissions (`df_cost_emissions`)  
- Calculates service efficiency metrics (cost per kgCO₂)  
- Plots cost vs emissions scatterplots  
- Runs **Pareto Frontier analysis** to find efficient workloads  
- Simulates **carbon tax impacts**  
- Generates finance–sustainability narratives with AI  
- Designs a **sustainable cloud strategy** for a new product team  

📌 *Outcome: Extends the analysis to optimize cost and carbon efficiency together.*  

---

## Synthetic Dataset  

⚠️ **Dataset Disclaimer**  
- The dataset used in this project is **synthetic**.  
- It was generated to simulate realistic patterns of **daily cloud workloads** across services (compute, storage, networking, AI/ML), regions, and projects.  
- Each record contains usage, cost, and emissions estimates.  
- Emissions are derived from:  
  - Service usage × energy factors (kWh per unit usage)  
  - Regional carbon intensity (kgCO₂ per kWh)  

We made this dataset **publicly accessible**, so others can reproduce the analysis and build upon the project.  

To make the dataset more realistic, we introduced **controlled variations**:  

To make this synthetic dataset behave like real usage rather than flat numbers, we introduced natural fluctuations: seasonal cycles across the year, weekend dips for enterprise workloads and spikes for consumer services, month-end and quarter-end surges, and regional holiday effects such as Diwali in India, Black Friday in the US, or Lunar New Year in Asia.  

We also added steady growth over time to reflect organic cloud adoption, random noise to avoid perfectly smooth curves, and differences in how projects and regions emphasize services (for example, retail leaning on Pub/Sub and load balancers, or Europe North showing heavier GenAI usage).  

Together these adjustments make the dataset **dynamic, diverse, and realistic**, while still being fully synthetic and safe to share publicly.  

---

## Outcomes  

- Showed how **BigQuery AI** can turn raw cloud usage data into **forecasts, insights, and what-if scenarios**.  
- Demonstrated **cost + carbon optimization** using BigFrames.  
- Built a workflow that links **sustainability analytics** with **business decision-making**.  
- Released a **synthetic public dataset** for reproducibility and community learning.  

---

## References  

- [BigQuery AI Documentation](https://cloud.google.com/bigquery/docs/generative-ai)  
- [BigFrames Documentation](https://cloud.google.com/python/docs/bigframes)  
- [Carbon Aware Computing Principles](https://www.greensoftware.foundation/projects/carbon-aware-computing)  

---

## Relevant Links  

- [Hackathon Writeup](https://www.kaggle.com/competitions/bigquery-ai-hackathon/writeups/new-writeup-1757690812851)   
- [Notebook 1: Sustainability AI: Forecasting Carbon Footprint](https://www.kaggle.com/code/nidhis4444/sustainability-ai-forecasting-carbon-footprint)
- [Notebook 2: Sustainability AI: Optimizing Cost and Carbon](https://www.kaggle.com/code/nidhis4444/sustainability-ai-optimizing-cost-and-carbon)
- [Cloud Carbon Emissions Dataset](https://www.kaggle.com/datasets/nidhis4444/cloud-carbon-emissions-dataset/data/data/data)  
- [Youtube Video](https://www.youtube.com/shorts/3qAbODZV5qw)
  
---

## Next Steps  

Future improvements could include:  
- Adding **real cloud billing datasets** for accuracy  
- Integrating **granular energy mix data** (hourly grid carbon intensity)  
- Expanding **BigFrames coverage** for pandas compatibility  
- Building **interactive dashboards** (Looker/OAC) for non-technical stakeholders  

---

🌍 *By combining cloud analytics with AI, we can move towards a more sustainable digital future — one query at a time.*  
