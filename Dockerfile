FROM python:3.12.11-alpine3.22@sha256:efcdfa6a6b2fd2afb9c7dfa9a5b288a6f68338b5cfdebe6b637d986067d85757

# Newer checkers consist of several modules, so each revision is a complete source directory.
# The commit SHA fixes the content; the build fails if that commit cannot be fetched.
ADD https://github.com/wellmanifest/dsl.git#550e5f441c709e15f2679c1af151352d1eba2f1e:src /opt/wellmanifest/dsl-550e5f/
ADD https://github.com/wellmanifest/dsl.git#b7d0595c95e5abbb48ebfdbdae0bc6d43c6f82f4:src /opt/wellmanifest/dsl-b7d059/
ADD https://github.com/wellmanifest/dsl.git#c9b44856168e80a0738342d0551c0f2ff64012c2:src /opt/wellmanifest/dsl-c9b448/

WORKDIR /workspace
COPY . /workspace

CMD ["python3", "-c", "import json, runpy, sys; schema=json.load(open('dsl-manifest.json', encoding='utf-8')).get('$schema'); base='https://raw.githubusercontent.com/wellmanifest/dsl/'; tail='/schemas/dsl-manifest.schema.json'; root=['--root','.']; profiles={base+'550e5f441c709e15f2679c1af151352d1eba2f1e'+tail:('dsl-550e5f',root),base+'b7d0595c95e5abbb48ebfdbdae0bc6d43c6f82f4'+tail:('dsl-b7d059',[]),base+'c9b44856168e80a0738342d0551c0f2ff64012c2'+tail:('dsl-c9b448',root)}; selected=profiles.get(schema); selected or sys.exit('DSL-MANIFEST-001: unsupported immutable manifest schema '+repr(schema)); source='/opt/wellmanifest/'+selected[0]; sys.path.insert(0,source); sys.argv=[source+'/dsl_check.py','validate',*selected[1],'dsl-manifest.json']; runpy.run_path(sys.argv[0],run_name='__main__')"]
