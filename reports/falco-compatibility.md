# Falco Compatibility Exception

Original chart: 4.8.3
Original application: 0.38.2
Replacement chart: 9.2.2
Replacement application: 0.45.2

Original error:
Initialization issues during scap_init.

The original runtime failed on both Kubernetes nodes.
The custom rules loaded successfully.
Kernel BTF was available on both nodes.

The newer release was selected to address suspected
runtime compatibility issues.

Ubuntu, kernel, Kubernetes cluster, modern eBPF
driver selection and existing security controls
were preserved.

DaemonSet readiness verified on both nodes.
Runtime detection testing follows in Task 7B.
