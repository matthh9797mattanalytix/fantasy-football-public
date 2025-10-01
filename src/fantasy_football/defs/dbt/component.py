import dagster as dg
from dagster_dbt import DbtProjectComponent, DbtProject
from pathlib import Path

@dg.component_instance
def load(context: dg.ComponentLoadContext) -> DbtProjectComponent:
    # Navigate from the fantasy_football package to analytics
    package_dir = Path(__file__).parent  # fantasy_football directory
    dbt_project_dir = package_dir.parent.parent.parent / "analytics"  # src/analytics
    
    return DbtProjectComponent(
        project=DbtProject(project_dir=str(dbt_project_dir)),
        select="fantasy_football"
    )
