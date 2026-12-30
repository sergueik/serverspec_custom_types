if File.exists?( 'spec/windows_spec_helper.rb')
  require_relative '../windows_spec_helper'
end

context 'Services' do
  describe command(<<-EOF
    Add-Type -AssemblyName System.ServiceProcess;

    $service_name = 'P9Rdr';
    $info = & sc.exe query $service_name |select-string "Type\\s+:\\s+([0-9])\\s+([a-z_]+)";
    write-output ('Value: {0}' -f ($info.matches[0].groups[1].Value)) ;
    write-output ('Constant: {0}'-f ([System.ServiceProcess.ServiceType]$info.matches[0].groups[1].Value));
    write-output ('TYPE: {0}' -f ( $info.matches[0].groups[2].value ));
  EOF
  ) do
    its(:stdout) { should contain 'Value: 1' }
    its(:stdout) { should contain 'Constant: KernelDriver' }
    its(:stdout) { should contain 'TYPE: KERNEL_DRIVER' }
  end	

end
context 'WMI' do
  service_name = 'P9Rdr'
  describe command(<<-EOF
    $service_name = '#{service_name}';
    get-cimInstance  -Query "SELECT * FROM Win32_Service WHERE Name LIKE '%${service_name}%' or DisplayName LIKE '%${service_name}%'" | format-list
  EOF
  ) do
    its(:stdout) { should match /ProcessId\s+:\s+[0-9]+/ }
    its(:stdout) { should match /Status\s+:\sOK/ }
    # https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/win32-service
    its(:stdout) { should match /State\s+:\s(?:Stopped|Running|Paused|Start Pending|Stop Pending|Unknown)\s*$/ }
    its(:stdout) { should match /Name\s+:\s#{service_name}Service_[0-9a-f]+$/ }
    its(:stdout) { should match /StartMode\s+:\sManual/ }
  end	
end
context 'Registry keys' do
  # NOTE: Cannot convert null to type "System.ServiceProcess.ServiceStartMode" due to enumeration values that are not valid. Specify one of the following  enumeration values and try again. The possible enumeration values are "Boot,System,Automatic,Manual,Disabled".
  describe command(<<-EOF
    Add-Type -AssemblyName System.ServiceProcess;
  
    $service_name = 'P9Rdr';
    $key = ('HKLM:\\SYSTEM\\CurrentControlSet\\Services\\{0}' -f $service_name );
    get-itemproperty $key |foreach-object {[PSCustomObject]@{
      ImagePath = $_.ImagePath
      DependOnService = $_.DependOnService
      Start = [System.ServiceProcess.ServiceStartMode]$_.Start
      Type = [System.ServiceProcess.ServiceType]$_.Type
      ErrorControl = $_.ErrorControl
    }} |format-list

    
    EOF
  ) do
    its(:stdout) { should match /ImagePath\s+:\s+System32\\drivers\\p9rdr.sys/ }
    its(:stdout) { should match /DependOnService\s:\s{RDBSS}/ }
    its(:stdout) { should match /Type\s+:\sKernelDriver/ }
    its(:stdout) { should match /Start\s+:\sManual/ }
  end	
end
  #
  #
  #    Start Type Constants
  #
  #    |Registry Value (REG_DWORD)|INF Constant|WDK / Win32 Constant|Description|
  #    |--------------------------|------------|--------------------------------|
  #    |0x0|SERVICE_BOOT_START|SERVICE_BOOT_START|Loaded by the boot loader before the kernel initializes (e.g., disk/bus drivers).|
  #    |0x1|SERVICE_SYSTEM_START|SERVICE_SYSTEM_START|Loaded during kernel initialization.|
  #    |0x2|SERVICE_AUTO_START|SERVICE_AUTO_START|Loaded automatically by the SCM during system startup.|
  #    |0x3|SERVICE_DEMAND_START|SERVICE_DEMAND_START|Loaded on demand (e.g., when a PnP device is detected or started manually).|
  #    |0x4|SERVICE_DISABLED|SERVICE_DISABLED|Driver is disabled and cannot be started.|
  #
  #
  #
  #    --Service Type Constants
  #
  #    |Registry Value (REG_DWORD)|INF / WDK Constant|Description|
  #    |--------------------------|------------------|-----------|
  #    |0x1|SERVICE_KERNEL_DRIVER|Standard kernel-mode device driver (.sys).|
  #    |0x2|SERVICE_FILE_SYSTEM_DRIVER|Kernel-mode file system driver.|
  #    |0x4|SERVICE_ADAPTER|Reserved (adapter arguments).|
  #    |0x8|SERVICE_RECOGNIZER_DRIVER|File system recognizer driver.|
  #    |0x10|SERVICE_WIN32_OWN_PROCESS|User-mode service running in its own process (used by UMDF host processes).|
  #    |0x20|SERVICE_WIN32_SHARE_PROCESS|User-mode service sharing a process (e.g., svchost.exe).|
  #
  #    ErrorControl Constants
  #
  #    |Registry Value (REG_DWORD)|INF / WDK Constant|Description|
  #    |--------------------------|------------------|-----------|
  #    |0x0|SERVICE_ERROR_IGNORE|Logs the error and continues startup without notifying the user.|
  #    |0x1|SERVICE_ERROR_NORMAL|Logs the error, displays a warning message, and continues startup.|
  #    |0x2|SERVICE_ERROR_SEVERE|Logs the error; if not already using LastKnownGood, restarts using LastKnownGood configuration.|
  #    |0x3|SERVICE_ERROR_CRITICAL|Logs the error; restarts with LastKnownGood, or fails with a bug check (BSOD) if already using it.|
  #
  #    https://learn.microsoft.com/en-us/windows-hardware/drivers/install/hklm-system-currentcontrolset-services-registry-tree
  #    https://learn.microsoft.com/en-us/windows-hardware/drivers/install/inf-addreg-directive
  #    SERVICE_SYSTEM_START and other are native Win32 C/C++ macro defined in winsvc.h
  #
  #
  #    there are equivalents:
  #    Microsoft documents all five values, including Boot and System, for .NET Framework 4.5 and later.
  #
  #    https://learn.microsoft.com/en-us/dotnet/api/system.serviceprocess.servicestartmode?view=netframework-4.5
  #    https://learn.microsoft.com/en-us/dotnet/api/system.serviceprocess.servicecontroller.starttype?view=net-11.0-pp&viewFallbackFrom=netframework-4.5#system-serviceprocess-servicecontroller-starttype
  #