# Cloud Platform CLIs (Windows twin of brewfiles/Brewfile.cloud)
# Non-winget installs (oci-cli, dbt Cloud CLI, az devops) live in Install-Cloud in install.ps1
@{
    Packages = @(
        @{ Id = 'Snowflake.SnowflakeCLI';   Name = 'Snowflake CLI (snow)' }
        @{ Id = 'Snowflake.SnowSQL';        Name = 'SnowSQL (snowsql)' }
        @{ Id = 'Databricks.DatabricksCLI'; Name = 'Databricks CLI' }
        @{ Id = 'Microsoft.AzureCLI';       Name = 'Azure CLI (az)' }
        @{ Id = 'Amazon.AWSCLI';            Name = 'AWS CLI (aws)' }
        @{ Id = 'Hashicorp.Terraform';      Name = 'Terraform' }
    )
}
