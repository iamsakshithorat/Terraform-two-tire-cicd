#define remote backend
terraform {
    backend "s3" {
        bucket = "terraform-80-bucket"
        key = "terraform.tfstate"
        region = "us-east-2"
      
    }
  
}
# define provider
provider "aws" {
    region = "us-east-2"
  
}
# define VPC
resource "aws_vpc" "tf-VPC" {
    cidr_block = var.vpc_cider
    tags={
        Name="TCS-VPC"
    }
  
}
# define private subnet
resource "aws_subnet" "tf-private-subnet" {
    vpc_id = aws_vpc.tf-VPC.id
    cidr_block = var.private_sub_cidr
    availability_zone = var.az1
    tags = {
      Name="${var.project_name}-private-subnet"
    }
}

#define public subnet
resource "aws_subnet" "tf-public-subnet" {
    vpc_id = aws_vpc.tf-VPC.id
    cidr_block = var.public-sub-cidr
    availability_zone = var.az2
    map_public_ip_on_launch = true      #auto assign ip =enable
    tags = {
      Name="${var.project_name}-public-subnet"
    }
    
}
#define internet gateway
resource "aws_internet_gateway" "tf-igw" {
    vpc_id = aws_vpc.tf-VPC.id
    tags = {
        Name="${var.project_name}-igw"
    }
}
#use existing route table which is created by vpc
resource "aws_default_route_table" "tf-main-rt" {
    default_route_table_id = aws_vpc.tf-VPC.default_route_table_id
    tags = {
      Name="${var.project_name}-main-RT"
    }

}
# define routes in main route table
resource "aws_route" "tf-route" {
    route_table_id = aws_vpc.tf-VPC.default_route_table_id
    destination_cidr_block = var.igw-rt-cidr
    gateway_id = aws_internet_gateway.tf-igw.id
}
# 
#define security group
resource "aws_security_group" "tf-sg" {
    vpc_id = aws_vpc.tf-VPC.id
    name = "${var.project_name}-sg"
    #incomeing rule
    ingress {
        description = "allow-ssh"
        to_port =  22
        from_port =  22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    ingress {
        description = "allow-http"
        to_port =  80
        from_port =  80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    } 
    ingress {
        description = "allow-mysql"
        to_port =  3306
        from_port =  3306
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
    egress {
        description = "allow all"
        to_port = 0
        from_port = 0
        protocol = -1
        cidr_blocks = ["0.0.0.0/0"]
    }

    depends_on = [ aws_vpc.tf-VPC ]
}
#define app server in private subnet
resource "aws_instance" "tf-app-server" {
    subnet_id = aws_subnet.tf-private-subnet.id
    availability_zone = var.az1
    ami=var.ami
    key_name = var.key_name
    instance_type = var.instance_type
    vpc_security_group_ids = [aws_security_group.tf-sg.id]
    tags = {
      Name="${var.project_name}-app-server"
    }
    depends_on = [ aws_security_group.tf-sg ]
  
}
#define web server in public subent
resource "aws_instance" "tf-web-server" {
    subnet_id = aws_subnet.tf-public-subnet.id
    availability_zone = var.az2
    ami=var.ami
    key_name = var.key_name
    instance_type = var.instance_type
    vpc_security_group_ids = [aws_security_group.tf-sg.id]
    tags = {
      Name="${var.project_name}-web-server"
    }
    depends_on = [ aws_security_group.tf-sg ]
}