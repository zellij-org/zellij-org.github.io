FROM docker.io/library/alpine:3.24

# Same versions as CI (.github/workflows/gh-pages.yml), from the official release builds.
ARG HUGO_VERSION=0.170.0
ARG MDBOOK_VERSION=0.5.4
ARG MDBOOK_LLMS_VERSION=v0.4.1
RUN apk add --no-cache bash curl gcompat libgcc \
    && case "$(uname -m)" in \
         x86_64)  hugo=amd64; mdbook=x86_64; llms=x86_64-unknown-linux-gnu ;; \
         aarch64) hugo=arm64; mdbook=aarch64; llms=aarch64-unknown-linux-gnu ;; \
         *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;; \
       esac \
    && curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}/hugo_${HUGO_VERSION}_linux-${hugo}.tar.gz" \
       | tar -xz -C /usr/local/bin hugo \
    && curl -fsSL "https://github.com/rust-lang/mdBook/releases/download/v${MDBOOK_VERSION}/mdbook-v${MDBOOK_VERSION}-${mdbook}-unknown-linux-musl.tar.gz" \
       | tar -xz -C /usr/local/bin mdbook \
    && llms_archive="mdbook-llms-${MDBOOK_LLMS_VERSION}-${llms}.tar.gz" \
    && curl -fsSL -o "/tmp/${llms_archive}" "https://github.com/ttdonovan/mdbook-llms/releases/download/${MDBOOK_LLMS_VERSION}/${llms_archive}" \
    && curl -fsSL -o "/tmp/${llms_archive}.sha256" "https://github.com/ttdonovan/mdbook-llms/releases/download/${MDBOOK_LLMS_VERSION}/${llms_archive}.sha256" \
    && (cd /tmp && sha256sum -c "${llms_archive}.sha256") \
    && tar -xzf "/tmp/${llms_archive}" -C /tmp \
    && install -m 0755 "/tmp/mdbook-llms-${MDBOOK_LLMS_VERSION}-${llms}/mdbook-llms" /usr/local/bin/mdbook-llms \
    && install -m 0755 "/tmp/mdbook-llms-${MDBOOK_LLMS_VERSION}-${llms}/mdbook-strip-frontmatter" /usr/local/bin/mdbook-strip-frontmatter \
    && rm -rf "/tmp/mdbook-llms-${MDBOOK_LLMS_VERSION}-${llms}" "/tmp/${llms_archive}" "/tmp/${llms_archive}.sha256"

# We must give it a bind address, otherwise it will listen to connections from
# 127.0.0.1. Since we connect to the server from "outside" the container, this
# doesn't work.
ENV HUGO_BIND=0.0.0.0
ENTRYPOINT ["bash", "./watch-serve.sh"]
