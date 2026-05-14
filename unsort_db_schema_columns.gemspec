require_relative "lib/unsort_db_schema_columns/version"

Gem::Specification.new do |spec|
  spec.name        = "unsort_db_schema_columns"
  spec.version     = UnsortDbSchemaColumns::VERSION
  spec.authors     = ["Jake Moffatt"]
  spec.email       = ["jake.moffatt@gmail.com"]

  spec.summary     = "Restore natural (database ordinal) column order in Rails schema.rb dumps."
  spec.description = <<~DESC
    Rails 8 (PR #53281) sorts schema.rb columns alphabetically. That breaks
    db:schema:load parity with production, Postgres column-alignment padding,
    add_column :after/:before, and bulk-import pipelines that depend on
    SELECT * column order. This gem prepends ActiveRecord::SchemaDumper to
    dump columns in the order the database actually stores them.
  DESC
  spec.license     = "MIT"
  spec.homepage    = "https://github.com/jakeonrails/unsort-db-schema-columns"

  spec.metadata = {
    "homepage_uri"      => spec.homepage,
    "source_code_uri"   => spec.homepage,
    "bug_tracker_uri"   => "#{spec.homepage}/issues",
    "changelog_uri"     => "#{spec.homepage}/blob/main/README.md",
    "rubygems_mfa_required" => "true",
  }

  spec.required_ruby_version = ">= 3.1"

  spec.files = Dir["lib/**/*", "README.md", "LICENSE.txt"]
  spec.require_paths = ["lib"]

  spec.add_dependency "activerecord", ">= 8.0", "< 9.0"
  spec.add_dependency "railties", ">= 8.0", "< 9.0"
end
