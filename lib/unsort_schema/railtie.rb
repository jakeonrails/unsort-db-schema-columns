require "rails/railtie"

module UnsortSchema
  class Railtie < ::Rails::Railtie
    initializer "unsort_schema.patch_schema_dumper" do
      ActiveSupport.on_load(:active_record) do
        require "unsort_schema/schema_dumper_patch"
      end
    end
  end
end
