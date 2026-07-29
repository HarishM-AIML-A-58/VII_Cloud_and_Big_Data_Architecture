#include <stdio.h>
#include <stdlib.h>

void perform_cloud_simulation() {
    printf("\n--- Virtual Machine Cloud Simulation ---\n");
    int num_vms = 4;
    int ram_per_vm = 4096; // MB
    printf("Total Virtual Machines Allocated: %d\n", num_vms);
    printf("Memory allocated per VM: %d MB\n", ram_per_vm);
    printf("Total Virtual Memory Allocated: %d MB\n", num_vms * ram_per_vm);
    printf("Status: Hypervisor is running normally.\n");
}

int main() {
    printf("=========================================\n");
    printf(" Hello, Virtual Cloud Computing World!   \n");
    printf(" Experiment 2: C Execution in Linux VM  \n");
    printf("=========================================\n");
    
    perform_cloud_simulation();
    
    return 0;
}
