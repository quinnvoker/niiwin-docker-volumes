class Ni0000010EnableExtensionForUuid < ActiveRecord::Migration[6.0]
  def change
    # Loading the pgcrypto extension requires superuser privileges for the user running the migration. That would be
    # the user specified in database.yml. From the PostreSQL docs:
    #
    # > Loading an extension requires the same privileges that would be required to create its component objects.
    #   For most extensions this means superuser or database owner privileges are needed.
    #   The user who runs CREATE EXTENSION becomes the owner of the extension for purposes of later privilege checks,
    #   as well as the owner of any objects created by the extension's script.
    #
    # The simplest way to solve this is by using ALTER ROLE myapp SUPERUSER; which is not a very secure solution but
    # works for development. For a production server you should instead use
    # [PostgreSQL Extension Whitelisting](https://github.com/dimitri/pgextwlist).
    # (From https://stackoverflow.com/a/46140191)
    enable_extension "pgcrypto" unless extension_enabled?("pgcrypto")
  end
end
