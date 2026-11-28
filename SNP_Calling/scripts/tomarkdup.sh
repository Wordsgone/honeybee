#!/usr/bin/env bash
set -euo pipefail
src_dir="/home/July/honeybee/SNP_Calling/02alignment"
out_script=./markdup.sh
>"$out_script"
echo '#!/usr/bin/env bash' > "$out_script"
echo 'set -euo pipefail' >> "$out_script"
for dir in "${src_dir}"/*;do
    [[ -d "${dir}" ]] || continue
    sub_name=$(basename "${dir}")
    echo $dir
    for sorted_bam in "${dir}"/*;do
        sample="${sorted_bam%.sorted.bam}"
        echo "gatk MarkDuplicates -I ${sorted_bam} -O ${sample}.sorted.markdup.bam -M ${sample}.sorted.markdup.metrics.txt" >> ${out_script}
    done
done
