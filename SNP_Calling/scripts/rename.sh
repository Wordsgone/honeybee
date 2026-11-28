bcftools reheader -s /home/July/honeybee/SNP_Calling/config/rename_map.txt \
		  -o /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz \
		  /home/July/honeybee/SNP_Calling/03variant//02filter/all.snp.filtered.norm.vcf.gz
bcftools index -t /home/July/honeybee/SNP_Calling/03variant/02filter/all.renamed.snp.filtered.norm.vcf.gz 
