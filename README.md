# Project 2 Check-In

## Stub Runs

By now, you have likely realized that it can be challenging to both troubleshoot
the workflow logic of nextflow while also figuring out the appropriate commands.
The `-stub-run` feature was added recently in Nextflow and allows you to perform
what's known as a dry run, which is a "fake" execution of the pipeline. In order
to do this, we include another section beneath the `script` directive in nextflow.

Consider the following process:

```
process FASTQC {

    container 'ghcr.io/bf528/fastqc:latest'
    label 'process_low'

    input:
    tuple val(sample), path(fastq)

    output:
    tuple val(sample), path("*.html"), emit: html
    tuple val(sample), path("*.zip"), emit: zip

    script:
    """
    fastqc $fastq
    """

    stub:
    """
    touch ${sample}_fastqc.html
    touch ${sample}_fastqc.zip
    """
}

```

If you recall, FASTQC creates two output files, which are named predictably:
<original_name>_fastqc.zip and <original_name>_fastqc.html.

When a pipeline is run with `-stub-run`, nextflow executes the commands contained
within `stub` instead of `script`. We can take advantage of a few native linux
utilities to enable these stub runs. 

`touch` is a program in linux that will either create a new file or update a timestamp
on an existing file. You do not need to do this, but if you run the following command:

```bash
touch test.txt
```

You will create an empty text file with the name test.txt 

`mkdir` should be familiar and is the program that allows you to create directories. 

## Try using -stub-run

I have given you some sample code that covers what you may have done already in the
first week of the project. We will walk through each portion to make sure you are all
able to progress through the initial phases of the project. 

With your nextflow environment active, please run the following command:

```bash
nextflow run main.nf -stub-run
```

You'll notice that we have not specified a `profile` for either `cluster`, `local`, `conda`
or `singularity`. The `touch` and `mkdir` programs are available in near every linux distribution
so we do not need to specify a special environment. 

## Setting up stub-run to work on your own

To use the `-stub-run` functionality, you do need some level of knowledge of what files will be 
created at the end of each process. You may need to look at the manual for each tool or in some cases,
I will do my best to include a `stub` block for you going forward. 

A few tips for using -stub-run effectively:

1. Make sure you list the correct outputs of each process

2. You do want to start with a channel that has your files in it as this will allow your
stub-run to reflect whether or not your workflow logic properly handles all of your samples

3. Use the name or sample value in the initial tuples to name the files uniquely using string
interpolation - i.e. ${sample_name}_fastqc.zip

## Expected outputs for the rest of the processes

MultiQC
- multiqc_report.html

STAR Align: 
- ${sample_name}.Aligned.out.bam or ${sample_name}.Aligned.sortedByCoord.out.bam
- ${sample_name}.Log.final.out

VERSE:
- ${sample_name}.exon.txt

CONCAT:
- `*.csv`


## A few tips on week 1

- We create a separate channel and use transpose() to allow us to run FASTQC individually on
each FASTQ file. While this would not make a huge difference in this experiment, it will be more
efficient if you were processing potentially hundreds of samples.

- You should not need to pass your python script in a channel to your process. To make a script
available in any nextflow process, you only need to do the following:

1. Place the script in a directory called bin/ at the root of your project directory
2. Make the script executable `chmod +x bin/<name-of-script>.py
3. When you use the script in your nextflow process, use it as such: `<name-of-script>.py`. You
should **not** call it with either `./<name-of-script>.py` or `python <name-of-script>.py`

- We will talk briefly about why, but you can pass the reference assembly and GTF file as a param
directly to the process for STAR_INDEX or whatever you chose to name it.

- STAR INDEX is a very intensive process so you can and should provide it the appropriate computational
resources to finish faster. You can greatly speed up the process by utilizing multiple cores. Requesting
multiple cores will have the side effect of also ensuring that you have requested enough RAM. Most indexers
will need to read and hold the entire genomic sequence in memory as it creates an index. 

- All three of this week's processes can run in parallel