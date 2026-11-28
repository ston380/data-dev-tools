# Data Tools (Windows twin of brewfiles/Brewfile.data)
# unixodbc/libiodbc are not needed: Windows ships its own ODBC driver manager.
# pgcli, parquet-tools, sqlfluff and playwright are installed via pipx in Install-Data.
@{
    Packages = @(
        # psql and friends: EDB installer limited to the command line tools (no server)
        @{ Id = 'PostgreSQL.PostgreSQL.17'; Name = 'PostgreSQL client tools (psql)'
           Override = '--mode unattended --unattendedmodeui none --enable-components commandlinetools' }
        @{ Id = 'Oracle.MySQLShell';        Name = 'MySQL Shell (mysqlsh)' }
        @{ Id = 'Microsoft.msodbcsql.18';   Name = 'Microsoft ODBC Driver 18 for SQL Server' }
        @{ Id = 'Microsoft.Sqlcmd';         Name = 'sqlcmd (go-sqlcmd)' }
        @{ Id = 'DuckDB.cli';               Name = 'DuckDB CLI' }
        @{ Id = 'jqlang.jq';                Name = 'jq' }
        @{ Id = 'MikeFarah.yq';             Name = 'yq' }
        @{ Id = 'Rclone.Rclone';            Name = 'rclone' }
    )
}
