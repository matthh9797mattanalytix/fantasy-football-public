from pydantic import Field, field_validator
from pydantic import StrictStr, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Config(BaseSettings):
    model_config = SettingsConfigDict(
        case_sensitive=False,
        env_file='.env',
        env_file_encoding='utf-8'
    )

    local_env: bool = Field(
        default=False,
        description="Set to True if running in a local environment"
    )
    dbt_database: StrictStr = Field(
        default="raw-prod-service-661e",
        description="DBT database name"
    )
    dbt_schema: StrictStr = Field(
        default="dbt_mhenderson",
        description="DBT schema name"
    )
    project_id: StrictStr = Field(
        ...,
        description="Google Cloud Project ID"
    )
    bucket_name: StrictStr = Field(
        ...,
        description="Google Cloud Storage bucket name"
    )
    dataset_id: StrictStr = Field(
        ...,
        description="BigQuery dataset ID"
    )
    slack_errors_channel: SecretStr = Field(
        ...,
        description="Slack webhook URL for error notifications"
    )
    slack_notifications_channel: SecretStr = Field(
        ...,
        description="Slack webhook URL for general notifications"
    )

    @field_validator('slack_errors_channel', mode='before')
    @classmethod
    def validate_slack_errors_channel(cls, value):
        if not value.startswith("https://hooks.slack.com/services/"):
            raise ValueError("Invalid Slack webhook URL")
        return value

    @field_validator('slack_notifications_channel', mode='before')
    @classmethod
    def validate_slack_notifications_channel(cls, value):
        if not value.startswith("https://hooks.slack.com/services/"):
            raise ValueError("Invalid Slack webhook URL")
        return value


config = Config()
