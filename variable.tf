 #define and assign variable
 variable "vpc_cider" {
    default = "10.0.0.0/16"
   
 }
 variable "private_sub_cidr" {
    default = "10.0.0.0/20"
   
 }
 variable "az1" {
    default = "us-east-2a"
   
 }
 variable "public-sub-cidr" {
    default = "10.0.16.0/20"
   
 }
 variable "az2" {
    default = "us-east-2b"
   
 }
 variable "project_name" {
   default = "TCS"
 }
 variable "igw-rt-cidr" {
    default = "0.0.0.0/0"
   
 }
 variable "ami" {
    default = "ami-04a8291398335a9ac"
   
 }
 variable "key_name" {
   default = "project_key"
 }
 variable "instance_type" {
    default = "t3.micro"
   
 }