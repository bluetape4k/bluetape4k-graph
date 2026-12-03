module Publication
  module CatalogVersion
    CATALOG_REF_PATTERN = /orElse\("([0-9a-f]{40,64})"\)/
    KOTLIN_VERSION_PATTERN = /^\s*kotlin\s*=\s*"([^"]+)"/

    module_function

    def path(root:, environment: ENV)
      explicit_path = environment["BLUETAPE4K_DEPENDENCIES_CATALOG_PATH"]
      return File.expand_path(explicit_path, root) if explicit_path && !explicit_path.empty?

      settings_path = File.join(root, "settings.gradle.kts")
      catalog_ref = File.read(settings_path).match(CATALOG_REF_PATTERN)&.[](1)
      raise ArgumentError, "catalog ref not found in #{settings_path}" unless catalog_ref

      File.join(root, ".gradle", "bluetape4k-dependencies", catalog_ref, "libs.versions.toml")
    end

    def kotlin_version(catalog_path)
      File.foreach(catalog_path) do |line|
        match = line.match(KOTLIN_VERSION_PATTERN)
        return match[1] if match
      end

      raise ArgumentError, "Kotlin version not found in #{catalog_path}"
    end
  end
end
