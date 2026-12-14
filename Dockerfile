FROM mambaorg/micromamba:1.5.8

LABEL org.opencontainers.image.title="BreedVarPipe" \
      org.opencontainers.image.description="Breed-specific SNP/INDEL detection from a multi-sample VCF" \
      org.opencontainers.image.source="https://github.com/biocoderep/BreedVarPipe-Pipeline-" \
      org.opencontainers.image.licenses="MIT"

COPY --chown=$MAMBA_USER:$MAMBA_USER environment.yml /tmp/environment.yml
RUN micromamba install -y -n base -f /tmp/environment.yml && micromamba clean -a -y

COPY --chown=$MAMBA_USER:$MAMBA_USER . /opt/breedvarpipe
ENV PATH=/opt/breedvarpipe/bin:$PATH \
    MPLCONFIGDIR=/tmp/matplotlib

WORKDIR /data
ENTRYPOINT ["/usr/local/bin/_entrypoint.sh", "breedvarpipe"]
CMD ["--help"]
