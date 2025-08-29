# GETTING AND CLEANING DATA COURSE PROJECTS

# Step 1: Merges the training and the test sets to create one data set.

# Step 1a: Download and unzip the files
url <- 'https://d396qusza40orc.cloudfront.net/getdata%2Fprojectfiles%2FUCI%20HAR%20Dataset.zip'
dest <- 'files.zip'
if (!file.exists(dest)) {
  message("File not found — downloading...")
  download.file(url, dest, mode = "wb")
} else {
  message("File exists. Skip download")
}
zipdir <- 'files'
if (!dir.exists(zipdir)) {
  message("Unzipping...")
  unzip(dest, exdir = zipdir)
} else {
  message("Folder already exists — skipping unzip.")
}

# Step 1b: Create a table of features (column names) and activity labels
features <- read.table("files/UCI HAR Dataset/features.txt", col.names = c("index", "feature"))
activity_labels <- read.table("files/UCI HAR Dataset/activity_labels.txt", col.names = c("id", "activity"))

# Step 1c: Load both training and test data sets
X_train <- read.table("files/UCI HAR Dataset/train/X_train.txt", col.names = features$feature)
y_train <- read.table("files/UCI HAR Dataset/train/y_train.txt", col.names = "Activity")
subject_train <- read.table("files/UCI HAR Dataset/train/subject_train.txt", col.names = "Subject")

X_test <- read.table("files/UCI HAR Dataset/test/X_test.txt", col.names = features$feature)
y_test <- read.table("files/UCI HAR Dataset/test/y_test.txt", col.names = "Activity")
subject_test <- read.table("files/UCI HAR Dataset/test/subject_test.txt", col.names = "Subject")

# Step 1d: Merge the tables together
X <- rbind(X_train, X_test)
Y <- rbind(y_train, y_test)
Subject <- rbind(subject_train, subject_test)
dataset <- cbind(Subject, Y, X)

#Step 2: Extracts only the measurements on the mean and standard deviation for each measurement.

#Step 2a: Extract the list of only names of variable containing either mean or std
mean_std_features <- grep("mean\\(\\)|std\\(\\)", features$feature)

#Step 2b: Extract the dataset with corresponding variables
tidy_dataset <- dataset[, c("Subject", "Activity", make.names(features$feature[mean_std_features]))]

#Step 3: Uses descriptive activity names to name the activities in the data set
tidy_dataset$Activity <- factor(tidy_dataset$Activity,
                                levels = activity_labels$id,
                                labels = activity_labels$activity)

#Step 4: Appropriately labels the data set with descriptive variable names
names(tidy_dataset) <- gsub("^t", "Time", names(tidy_dataset))          # Change t to Time
names(tidy_dataset) <- gsub("^f", "Frequency", names(tidy_dataset))     # Change f to Frequency
names(tidy_dataset) <- gsub("Acc", "Accelerometer", names(tidy_dataset))# Change Acc to Accelerometer
names(tidy_dataset) <- gsub("Gyro", "Gyroscope", names(tidy_dataset))   # Change Gyro to Gyroscope
names(tidy_dataset) <- gsub("Mag", "Magnitude", names(tidy_dataset))    # Change Mag to Magnitude
names(tidy_dataset) <- gsub("BodyBody", "Body", names(tidy_dataset))    # fix duplicate Body
names(tidy_dataset) <- gsub("\\(\\)", "", names(tidy_dataset))          # remove ()
names(tidy_dataset) <- gsub("-", ".", names(tidy_dataset))              # replace - with .

#Step 5: From the data set in step 4, creates a second, independent tidy data set with the average of each variable for each activity and each subject.

#Step 5a: Create an independent tidy dataset
library(dplyr)
summary_dataset <- tidy_dataset %>%
  group_by(Subject, Activity) %>%
  summarise(across(everything(), mean), .groups = "drop")

#Step 5b: Save the independent dataset
file_name <- "summary_dataset.csv"
if (!file.exists(file_name)) {
  write.csv(summary_dataset, file_name, row.names = FALSE)
  message("File saved as ", file_name)
} else {
  message("File '", file_name, "' already exists. Skipping save.")
}

#Step 5c: Save the indepedent dataset as .txt files
file_name <- "tidy_dataset.txt"
if (!file.exists(file_name)) {
  write.table(summary_dataset, file_name, row.name = FALSE)
  message("File saved as ", file_name)
} else {
  message("File '", file_name, "' already exists. Skipping save.")
}