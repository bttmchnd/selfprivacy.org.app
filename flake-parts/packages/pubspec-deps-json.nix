{ pkgs, ... }:

pkgs.runCommand "pubspec-deps.json"
  {
    nativeBuildInputs = [ pkgs.yq ];
    src = ../../pubspec.lock;
  }
  ''
    yq '
      .packages | to_entries | map({
        name: .key,
        version: .value.version,
        source: .value.source,
        isDirect: ((.value.dependency // "transitive") | startswith("direct")),
        homepage: (
          if .value.source == "hosted" and .value.description.url == "https://pub.dev"
          then "https://pub.dev/packages/" + .key
          else null
          end
        ),
        changelog: (
          if .value.source == "hosted" and .value.description.url == "https://pub.dev"
          then "https://pub.dev/packages/" + .key + "/changelog"
          else null
          end
        )
      }) | { dependencies: . }
    ' < "$src" > "$out"
  ''
