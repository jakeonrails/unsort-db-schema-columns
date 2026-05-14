require "rails/railtie"

module UnsortDbSchemaColumns
  class Railtie < ::Rails::Railtie
    initializer "unsort_db_schema_columns.patch_schema_dumper" do
      ActiveSupport.on_load(:active_record) do
        require "unsort_db_schema_columns/schema_dumper_patch"
      end
    end
  end
end
