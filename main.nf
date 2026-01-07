#!/usr/bin/env nextflow

include {FASTQC} from './modules/fastqc'
include {INDEX} from './modules/star_index'
include {PARSE_GTF} from './modules/parse_gtf'
include {STAR_ALIGN} from './modules/star_align'
include {MULTIQC} from './modules/multiqc'
include {VERSE} from './modules/verse'
include {CONCAT} from './modules/concat'

workflow {
    
    Channel.fromFilePairs(params.reads).transpose().set{ fastqc_ch }
    Channel.fromFilePairs(params.reads).set { align_ch }
    
    
    PARSE_GTF(params.gtf)
    FASTQC(fastqc_ch)
    INDEX(params.genome, params.gtf)

    STAR_ALIGN(align_ch, INDEX.out.index)

    FASTQC.out.zip
        .map { sample_id, file -> file }
        .mix(STAR_ALIGN.out.log
            .map{ sample_id, file -> file }
        )
        .collect()
        .set{multiqc_ch}

    MULTIQC(multiqc_ch)

    VERSE(STAR_ALIGN.out.bam, params.gtf )

    VERSE.out.counts.map{ it[1]}.collect().set{ concat_ch}

    CONCAT(concat_ch)

    multiqc_ch.view()
}
