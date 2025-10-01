from datetime import datetime
import pytz

from fantasy_football.defs.dlt.fetch.fixtures import FixturesFetcher


# @TODO: I'm sure this can be optimized, but for now it works
def get_teams_that_played_on_date(fixture_date: datetime) -> list[int]:
    """
    Fetches fixtures and returns a list of team IDs that played a finished
    game on the specified date (UTC).
    """
    fetcher = FixturesFetcher()
    fixtures = fetcher.fetch()

    team_ids = set()
    for fixture in fixtures:
        # Ensure the fixture has a kickoff_time and is marked as finished
        if kickoff_time_str := fixture.get("kickoff_time"):
            if fixture.get("finished"):
                kickoff_time = datetime.fromisoformat(
                    kickoff_time_str.replace("Z", "+00:00")
                ).astimezone(pytz.utc)

                if kickoff_time.date() == fixture_date.date():
                    if team_h := fixture.get("team_h"):
                        team_ids.add(team_h)
                    if team_a := fixture.get("team_a"):
                        team_ids.add(team_a)
    return list(team_ids)
