{
  lib,
  buildNpmPackage,
  fetchurl,
}:

buildNpmPackage rec {
  pname = "js-yaml";
  version = "5.5.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/${pname}/-/${pname}-${version}.tgz";
    hash = "sha256-I8suEhrWms0V/HhrepJlqB7uqp9oTuc+cX1uzb2LDJA=";
  };

  npmDepsHash = "sha256-Em0ezrcdZOzrXyO4lbmYw2qeIZavxjwCjRiuyAQxCa8=";

  postPatch = ''
    cp ${./package-lock.json} package-lock.json
    cp ${./package.json} package.json
  '';

  dontNpmBuild = true;

  meta = {
    description = "YAML 1.2 parser and serializer";
    homepage = "https://github.com/nodeca/js-yaml";
    license = lib.licenses.mit;
  };
}
