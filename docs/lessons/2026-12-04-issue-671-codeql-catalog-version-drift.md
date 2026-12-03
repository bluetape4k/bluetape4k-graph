# CodeQL과 소비자 smoke는 중앙 Kotlin catalog를 읽어야 한다

## 맥락

CodeQL의 `java-kotlin` 분석 단계와 `graph-core` 소비자 컴파일 smoke가 중앙
`bluetape4k-dependencies` catalog의 현재 Kotlin 버전과 분리된 `2.4.10`을
검사하거나 사용했다. catalog가 `2.4.21`로 갱신된 뒤 CodeQL의 Kotlin extractor
단계가 실패했고, 소비자 smoke도 실제 빌드와 다른 compiler plugin을 선택할
위험이 생겼다.

## 판단과 발견

- CodeQL workflow는 `settings.gradle.kts`의 immutable catalog ref로 catalog를
  가져온 뒤 checksum을 검증하고, catalog의 `kotlin` 값을 읽어야 한다. 고정된
  버전 문자열을 grep하는 방식은 다음 catalog 갱신에서 다시 drift를 만든다.
- 소비자 smoke는 Gradle 설정을 별도로 복제하지 않고 저장소의 catalog cache 또는
  `BLUETAPE4K_DEPENDENCIES_CATALOG_PATH`를 읽는 공통 resolver를 사용해야 한다.
- CI 계약 테스트는 workflow와 smoke에 다시 고정 버전 문자열이 들어오는 것을
  차단해야 한다.

## 결과

`.github/workflows/codeql.yml`은 중앙 catalog의 Kotlin 버전을 검증하고 Gradle이
그 catalog를 사용하도록 경로를 전달한다. `catalog_version.rb`는 catalog 경로와
Kotlin 버전을 한 곳에서 해석하며, `graph_core_consumer_compile_smoke.rb`는 이를
사용해 동일한 Kotlin compiler plugin으로 소비자 프로젝트를 컴파일한다.

## 검증

- `python3 .github/scripts/test_ci_routing_policy.py`: 13개 통과.
- `ruby scripts/publication/catalog_version_test.rb`: 4개 테스트, 4개 assertion 통과.
- `ruby scripts/publication/publication_pom_audit_test.rb`: 9개 테스트, 22개 assertion 통과.
- `ruby scripts/publication/publication_pom_integration_test.rb`: 2개 테스트, 6개 assertion 통과.
- `ruby scripts/publication/graph_core_consumer_compile_smoke.rb`: `PASS`,
  `compileKotlin`, `BUILD SUCCESSFUL`.
- `./gradlew :bluetape4k-graph-core:test --rerun-tasks --no-daemon
  --no-configuration-cache`: `428 passing`, `6 pending`, `BUILD SUCCESSFUL`.
- `actionlint .github/workflows/codeql.yml`: 통과.

## 향후 지침

공유 dependency catalog를 갱신할 때 workflow, publication smoke, 계약 테스트가
동일한 catalog source를 읽는지 확인한다. 새 고정 compiler 버전 검사는 catalog
갱신을 따라가지 못하므로 추가하지 않는다. 저장소 전체 `actionlint`의 기존
`SC2337` 세 건은 이 변경과 별도의 유지보수 이슈로 다룬다.

## 추적

- GitHub issue: [#671](https://github.com/bluetape4k/bluetape4k-graph/issues/671)
