#config.sh

#Project root
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

#Input data
RAW_FASTQ_DIR="$PROJECT_DIR/data/00_fastq"

#Directories
QC_DIR="$PROJECT_DIR/results/01_qc_reads"
FLYE_DIR="$PROJECT_DIR/results/02_flye_assembly"
MEDAKA_DIR="$PROJECT_DIR/results/03_medaka"
QUAST_DIR="$PROJECT_DIR/results/04_quast"
GENOMAD_DIR="$PROJECT_DIR/results/05_genomad"
BACPHLIP_DIR="$PROJECT_DIR/results/06_bacphlip"
IPHOP_DIR="$PROJECT_DIR/results/07_iphop"
ANNOTATION_DIR="$PROJECT_DIR/results/08_annotation"


#Parameters
THREADS=12
GENOME_SIZE=100k

#Conda environments
NANOSTAT_ENV="nanostat"
FLYE_ENV="flye"
MEDAKA_ENV="medaka"
QUAST_ENV="quast"
GENOMAD_ENV="genomad"
BACPHLIP_ENV="bacphlip"
IPHOP_ENV="iphop"
PHAROKKA_ENV="pharokka"
PHOLD_ENV="phold_gpu"
PHYNTENY_ENV="phynteny"

#Databases
GENOMAD_DB="$PROJECT_DIR/databases/genomad_db"
IPHOP_DB="$PROJECT_DIR/databases/iphop_db"
PHAROKKA_DB="$PROJECT_DIR/databases/pharokka"
