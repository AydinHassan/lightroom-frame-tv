import sys
from pathlib import Path

from samsungtvws import SamsungTVWS


def connect(host):
    tv = SamsungTVWS(
        host,
        port=8002,
        token_file=str(Path(__file__).with_name("token.txt")),
        name="Lightroom",
        timeout=60,
    )
    return tv.art()


def delete_existing(art, content_ids):
    on_tv = {item["content_id"] for item in art.available("MY-C0002")}
    existing = [cid for cid in content_ids if cid in on_tv]
    if existing:
        art.delete_list(existing)


host, command, *args = sys.argv[1:]
art = connect(host)

if command == "upload":
    image, *old_ids = args
    content_id = art.upload(Path(image).read_bytes(), file_type="JPEG", matte="none", portrait_matte="none")
    art.select_image(content_id, show=True)
    delete_existing(art, old_ids)
    print(content_id)
elif command == "delete":
    delete_existing(art, args)
else:
    sys.exit(f"unknown command {command}")
