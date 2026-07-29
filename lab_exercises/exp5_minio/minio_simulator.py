"""
MinIO S3-Compatible Cloud Object Storage Simulator (Experiment 5)
Provides interactive CLI operations for managing buckets, uploading objects,
downloading objects, listing contents with metadata, and removing objects.
"""

import os
import sys
from minio import Minio
from minio.error import S3Error

class MinIOCloudStorageManager:
    def __init__(self, endpoint="localhost:9000", access_key="minioadmin", secret_key="minioadmin"):
        print(f"[+] Initializing connection to MinIO Server at {endpoint}...")
        self.client = Minio(
            endpoint,
            access_key=access_key,
            secret_key=secret_key,
            secure=False
        )

    def create_bucket(self, bucket_name):
        try:
            if not self.client.bucket_exists(bucket_name):
                self.client.make_bucket(bucket_name)
                print(f"[SUCCESS] Cloud Bucket '{bucket_name}' created successfully.")
            else:
                print(f"[INFO] Cloud Bucket '{bucket_name}' already exists.")
        except S3Error as err:
            print(f"[ERROR] Failed to create bucket: {err}")

    def upload_object(self, bucket_name, object_key, file_path):
        if not os.path.exists(file_path):
            print(f"[ERROR] Local file '{file_path}' does not exist.")
            return
        try:
            self.client.fput_object(bucket_name, object_key, file_path)
            print(f"[SUCCESS] File '{file_path}' uploaded to bucket '{bucket_name}' as Key: '{object_key}'.")
        except S3Error as err:
            print(f"[ERROR] Upload failed: {err}")

    def download_object(self, bucket_name, object_key, destination_path):
        try:
            self.client.fget_object(bucket_name, object_key, destination_path)
            print(f"[SUCCESS] Object '{object_key}' downloaded from bucket '{bucket_name}' to '{destination_path}'.")
        except S3Error as err:
            print(f"[ERROR] Download failed: {err}")

    def list_objects(self, bucket_name):
        try:
            print(f"\n--- Objects in Bucket '{bucket_name}' ---")
            objects = self.client.list_objects(bucket_name)
            count = 0
            for obj in objects:
                count += 1
                print(f"[{count}] Key: {obj.object_name:<20} | Size: {obj.size:<8} Bytes | Last Modified: {obj.last_modified}")
            if count == 0:
                print("No objects found in this bucket.")
            print("-" * 50)
        except S3Error as err:
            print(f"[ERROR] Listing failed: {err}")

    def delete_object(self, bucket_name, object_key):
        try:
            self.client.remove_object(bucket_name, object_key)
            print(f"[SUCCESS] Object '{object_key}' deleted from bucket '{bucket_name}'.")
        except S3Error as err:
            print(f"[ERROR] Deletion failed: {err}")

def print_menu():
    print("\n" + "="*45)
    print("  MinIO Local Cloud Object Storage Simulator  ")
    print("="*45)
    print("1. Create Cloud Bucket")
    print("2. Upload Object (Put Object)")
    print("3. Download Object (Get Object)")
    print("4. List Bucket Contents & Metadata")
    print("5. Delete Object")
    print("6. Exit")
    print("="*45)

def main():
    manager = MinIOCloudStorageManager()
    default_bucket = "studentbucket"
    
    # Auto-initialize default bucket for demonstration
    manager.create_bucket(default_bucket)

    while True:
        print_menu()
        choice = input("Enter choice (1-6): ").strip()
        if choice == '1':
            b_name = input("Enter Bucket Name: ").strip() or default_bucket
            manager.create_bucket(b_name)
        elif choice == '2':
            f_path = input("Enter Local File Path: ").strip()
            key = input("Enter Object Key (Cloud File Name): ").strip()
            manager.upload_object(default_bucket, key, f_path)
        elif choice == '3':
            key = input("Enter Object Key to Download: ").strip()
            dest = input("Enter Save Destination Path: ").strip()
            manager.download_object(default_bucket, key, dest)
        elif choice == '4':
            manager.list_objects(default_bucket)
        elif choice == '5':
            key = input("Enter Object Key to Delete: ").strip()
            manager.delete_object(default_bucket, key)
        elif choice == '6':
            print("Exiting Object Storage Manager simulator.")
            break
        else:
            print("Invalid selection. Try again.")

if __name__ == "__main__":
    main()
