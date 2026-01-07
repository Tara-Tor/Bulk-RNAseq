process VERSE {
    label 'process_high'
    container 'ghcr.io/bf528/verse:latest'
    publishDir params.outdir, mode: 'copy'

    input:
    tuple val(sample_id), path(bam_file)
    path gtf

    output:
    tuple val(sample_id), path("${sample_id}.exon.txt"), emit: counts

    script:
    """
    verse -a ${gtf} -o ${sample_id} ${bam_file}
    """

    stub:
    """
    touch ${sample_id}.exon.txt
    """
}