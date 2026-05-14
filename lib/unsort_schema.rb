require "unsort_schema/version"
require "unsort_schema/railtie" if defined?(Rails::Railtie)
require "unsort_schema/schema_dumper_patch" unless defined?(Rails::Railtie)
