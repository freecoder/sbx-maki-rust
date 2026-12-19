$MyTag = Get-Date -Format "yyyyMMddHHmm"
docker buildx build --no-cache --platform linux/amd64 -t freecoderhub/sbx-maki-rust:$MyTag -t freecoderhub/sbx-maki-rust:latest --push .

