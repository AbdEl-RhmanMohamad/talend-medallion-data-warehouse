# Main_Medallion_Pipeline

Orchestrator job that runs the full medallion pipeline in order.

![Main_Medallion_Pipeline canvas](images/Main_Medallion_Pipeline.png)

## Inputs

Context values from the `MedallionDW` group.

## Outputs

Bronze, Silver, and Gold jobs executed sequentially.

## Main components

`tRunJob` x3 with OnSubjobOk links; whole context transmitted to each child job.

## Logic

Run this job to execute the complete pipeline. It stops the chain if a layer job fails.

## Configuration

Connection and path settings come from the `MedallionDW` context group (`db_host`, `db_port`, `db_name`, `db_user`, `db_password`, `data_dir`). Values in this repository are placeholders.
