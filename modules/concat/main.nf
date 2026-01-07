process CONCAT {
    label 'process_high'
    container 'ghcr.io/bf528/pandas:latest'
    publishDir params.outdir

    input:
    path exon_files

    output:
    path "verse_concat.csv"

    script:
    """
    verse_concat.py -i ${exon_files.join(' ')} -o verse_concat.csv
    """

    stub:
    """
    touch verse_concat.csv
    """
}