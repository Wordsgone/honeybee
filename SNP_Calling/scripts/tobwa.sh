#!/usr/bin/env bash
set -euo pipefail
src_dir="/home/July/honeybee/SNP_Calling/01qc"
ref="/home/July/honeybee/SNP_Calling/reference/GCF_003254395.2_Amel_HAv3.1_genomic.fna"
target_dir="/home/July/honeybee/SNP_Calling/02alignment"
out_script="./bwa.sh"
>"$out_script"
echo '#!/usr/bin/env bash' > "$out_script"
echo 'set -euo pipefail' >> "$out_script"

for dir in "${src_dir}"/*; do
    [[ -d "${dir}" ]] || continue
    sub_name=$(basename "${dir}")
    mkdir -p "${target_dir}/${sub_name}"
    echo "${target_dir}/${sub_name}"
    for fq1 in "${dir}"/*_1.clean.fastq.gz; do
        fq2="${fq1/_1.clean.fastq.gz/_2.clean.fastq.gz}"
        if [[ ! -f "${fq2}" ]]; then
            echo "no fastq2!"
            continue
        fi
        fq1_name=$(basename "$fq1")
        fq2_name=$(basename "$fq2")
        sample="${fq1_name%_1.clean.fastq.gz}"
       echo "bwa mem -t 6 -R '@RG\tID:${sub_name}_${sample}\tSM:${sample}\tPL:ILLUMINA' ${ref} ${fq1} ${fq2} | samtools sort -@ 4 -o ${target_dir}/${sub_name}/${sample}.sorted.bam -" >> "$out_script"
echo "samtools index -@ 4 ${target_dir}/${sub_name}/${sample}.sorted.bam" >> "$out_script"
    done
done 
