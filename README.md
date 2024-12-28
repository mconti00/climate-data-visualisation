# Climate data visualisation


## Getting started

To make it easy for you to get started with GitLab, here's a list of recommended next steps.

## Add your files

- [ ] [Create](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#create-a-file) or [upload](https://docs.gitlab.com/ee/user/project/repository/web_editor.html#upload-a-file) files
- [ ] [Add files using the command line](https://docs.gitlab.com/ee/gitlab-basics/add-file.html#add-a-file-using-the-command-line) or push an existing Git repository with the following command:

```
cd existing_repo
git remote add origin https://gitlab.com/mconti00/climate-data-visualisation.git
git branch -M main
git push -uf origin main
```

## Fetching the necessary data to run the code successfully!

Because some of the datasets were too big to be uploaded onto Gitlab, in order to run the code yourself, it is necessary to fetch the data externally by contacting the owner.

The directories "./datasets/{name_of_dataset}" where {name_of_dataset}={ERA5_history, MPI, etc.} are reserved for these data to be externally imported.
