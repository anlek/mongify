module Mongify
  module Database
    #
    # Sql connection configuration
    #
    #
    # Basic format should look something like this:
    #
    #   sql_connection do
    #     adapter   "mysql"
    #     host      "localhost"
    #     username  "root"
    #     password  "passw0rd"
    #     database  "my_database"
    #   end
    # Possible attributes:
    #
    #   adapter
    #   host
    #   database
    #   username
    #   password
    #   port
    #   encoding
    #   socket
    #   batch_size
    #
    class SqlConnection < Mongify::Database::BaseConnection

      # List of required fields to bulid a valid sql connection
      REQUIRED_FIELDS = %w{host adapter database}

      def initialize(options={})
        options['batch_size'] ||= 10000
        super(options)
      end

      # Setups up an active_record connection
      def setup_connection_adapter
        ActiveRecord::Base.establish_connection(self.to_hash)
      end

      # Returns true or false depending if the record is valid
      def valid?
        return false unless @adapter
        if sqlite_adapter?
          return true if @database
        else
          return super
        end
        false
      end

      # Returns true if the database can be reached.
      # Returns false if a sqlite database is missing (connecting would create an empty one) and raises
      # an ActiveRecord::ActiveRecordError with the reason if the database server can't be reached.
      def has_connection?
        setup_connection_adapter
        return false if sqlite_adapter? && sqlite_database_missing?
        ActiveRecord::Base.connection.verify!
        true
      end

      # Returns the active_record connection
      # NOTE: ActiveRecord only connects once the connection is used
      def connection
        setup_connection_adapter
        ActiveRecord::Base.connection
      end

      # Returns all the tables in the database server, sorted by name
      # (the order ActiveRecord returns them in depends on the database)
      def tables
        return nil unless has_connection?
        self.connection.tables.sort
      end

      # Returns all the columns for a given table
      def columns_for(table_name)
        self.connection.columns(table_name)
      end

      # Returns an array with hash values of all the records in a given table
      def select_rows(table_name, &block)
        return self.connection.select_all("SELECT * FROM #{table_name}") unless block_given?

        row_count = count(table_name);
        pages = (row_count.to_f/batch_size).ceil
        (1..pages).each do |page|
          rows = select_paged_rows(table_name, batch_size, page)
          yield rows, page, pages
        end

      end

      def select_paged_rows(table_name, batch_size, page)
        if adapter == "sqlserver"
          offset = (page - 1) * batch_size
          return connection.select_all(
            "SELECT * FROM
                        (
                            SELECT TOP #{offset+batch_size} *, ROW_NUMBER() OVER (ORDER BY (SELECT 1)) AS rnum
                            FROM #{table_name}
                        ) #{table_name}
                        WHERE rnum > #{offset}"
          )
        end
        connection.select_all("SELECT * FROM #{table_name} LIMIT #{batch_size} OFFSET #{(page - 1) * batch_size}")
      end

      # Returns an array with hash values of the records in a given table specified by a query
      def select_by_query(query)
        self.connection.select_all(query)
      end

      def count(table_name, where = nil)
        q = "SELECT COUNT(*) FROM #{table_name}"
        q = "#{q} WHERE #{where}" if where
        self.connection.select_value(q).to_i
      end

      def execute(query)
        self.connection.execute(query)
      end

      #######
      private
      #######
      # Used to check if this is a sqlite connection
      def sqlite_adapter?
        @adapter && (@adapter.downcase == 'sqlite' || @adapter.downcase == 'sqlite3')
      end

      # Used to check if a sqlite database can't be opened, read-only so that it isn't created
      def sqlite_database_missing?
        read_only_database = @database.to_s.sub(/([?&]mode=)rwc?\b/, '\1ro')
        SQLite3::Database.new(read_only_database, :readonly => true).close
        false
      rescue SQLite3::CantOpenException
        true
      end
    end
  end
end