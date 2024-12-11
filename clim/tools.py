import os
import netCDF4
import pandas as pd
import subprocess

def nc_processing(nc_file_path):
    cmd_sample_type = f'ncdump -k {nc_file_path}'
    subprocess.run(cmd_sample_type, shell=True)
    cmd_sample_headings = f'ncdump -h {nc_file_path}'
    subprocess.run(cmd_sample_headings, shell=True)

