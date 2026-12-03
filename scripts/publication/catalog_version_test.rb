require "minitest/autorun"
require "tmpdir"

require_relative "catalog_version"

class CatalogVersionTest < Minitest::Test
  def test_reads_kotlin_version_from_central_catalog
    Dir.mktmpdir("catalog-version") do |root|
      catalog_path = File.join(root, "libs.versions.toml")
      File.write(catalog_path, <<~TOML)
        [versions]
        kotlin = "2.4.21"
      TOML

      assert_equal "2.4.21", Publication::CatalogVersion.kotlin_version(catalog_path)
    end
  end

  def test_resolves_explicit_catalog_path
    root = "/workspace/graph"
    environment = { "BLUETAPE4K_DEPENDENCIES_CATALOG_PATH" => ".catalog/libs.versions.toml" }

    assert_equal(
      File.join(root, ".catalog/libs.versions.toml"),
      Publication::CatalogVersion.path(root: root, environment: environment),
    )
  end

  def test_resolves_catalog_cache_from_settings_ref
    Dir.mktmpdir("catalog-version") do |root|
      File.write(
        File.join(root, "settings.gradle.kts"),
        '.orElse("c44ec6c47aa3a8dc3e862dbd7d041eb9d78355f3")',
      )

      assert_equal(
        File.join(
          root,
          ".gradle/bluetape4k-dependencies/c44ec6c47aa3a8dc3e862dbd7d041eb9d78355f3/libs.versions.toml",
        ),
        Publication::CatalogVersion.path(root: root, environment: {}),
      )
    end
  end

  def test_rejects_catalog_without_kotlin_version
    Dir.mktmpdir("catalog-version") do |root|
      catalog_path = File.join(root, "libs.versions.toml")
      File.write(catalog_path, "[versions]\n")

      assert_raises(ArgumentError) { Publication::CatalogVersion.kotlin_version(catalog_path) }
    end
  end
end
