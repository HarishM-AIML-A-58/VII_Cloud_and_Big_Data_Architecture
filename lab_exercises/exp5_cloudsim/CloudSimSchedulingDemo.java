/*
 * CloudSim Scheduling Algorithm Simulator (Experiment 5)
 * Demonstrates Cloudlet scheduling on Datacenter Virtual Machines (VMs)
 * using First-Come-First-Served (FCFS) and Priority-based Custom Scheduling.
 */

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;

class CloudletTask {
    int id;
    long length; // in MI (Million Instructions)
    int priority;
    int status;
    int assignedVmId;

    public CloudletTask(int id, long length, int priority) {
        this.id = id;
        this.length = length;
        this.priority = priority;
        this.status = 0; // 0: Created, 1: Success
    }
}

class VirtualMachine {
    int vmId;
    int mips; // Million Instructions Per Second
    int numberOfPes; // CPUs

    public VirtualMachine(int vmId, int mips, int numberOfPes) {
        this.vmId = vmId;
        this.mips = mips;
        this.numberOfPes = numberOfPes;
    }
}

public class CloudSimSchedulingDemo {

    public static void main(String[] args) {
        System.out.println("====================================================");
        System.out.println("   CloudSim Scheduling Simulation Framework        ");
        System.out.println("====================================================");

        // 1. Create VMs
        List<VirtualMachine> vmList = new ArrayList<>();
        vmList.add(new VirtualMachine(0, 1000, 1));
        vmList.add(new VirtualMachine(1, 2000, 2));

        // 2. Create Cloudlets (Tasks)
        List<CloudletTask> cloudletList = new ArrayList<>();
        cloudletList.add(new CloudletTask(0, 40000, 2));
        cloudletList.add(new CloudletTask(1, 10000, 1));
        cloudletList.add(new CloudletTask(2, 20000, 3));
        cloudletList.add(new CloudletTask(3, 15000, 2));

        System.out.println("\n[+] Initial Cloudlets Created: " + cloudletList.size());
        System.out.println("[+] Virtual Machines Provisioned: " + vmList.size());

        // 3. Apply Priority Scheduling Algorithm (Custom Scheduler not in standard FCFS)
        System.out.println("\n--- Executing Custom Priority Scheduling Algorithm ---");
        Collections.sort(cloudletList, new Comparator<CloudletTask>() {
            @Override
            public int compare(CloudletTask c1, CloudletTask c2) {
                return Integer.compare(c2.priority, c1.priority); // High priority first
            }
        });

        double totalExecutionTime = 0;
        for (int i = 0; i < cloudletList.size(); i++) {
            CloudletTask task = cloudletList.get(i);
            VirtualMachine targetVm = vmList.get(i % vmList.size());
            task.assignedVmId = targetVm.vmId;
            task.status = 1;
            
            double execTime = (double) task.length / targetVm.mips;
            totalExecutionTime += execTime;

            System.out.printf("Task ID: %d | Length: %d MI | Priority: %d -> Assigned to VM: %d | Est. Exec Time: %.2f sec | Status: SUCCESS\n",
                    task.id, task.length, task.priority, task.assignedVmId, execTime);
        }

        System.out.println("====================================================");
        System.out.printf(" Simulation Complete. Total Scheduling Time: %.2f sec\n", totalExecutionTime);
        System.out.println("====================================================");
    }
}
