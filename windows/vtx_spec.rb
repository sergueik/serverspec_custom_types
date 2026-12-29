if File.exists?( 'spec/windows_spec_helper.rb')
  # Copyright (c) Serguei Kouzmine
  require_relative '../windows_spec_helper'
end
context "vtx" do
  # NOTE: Out-String : A parameter cannot be found that matches parameter name 'encoding'
  describe command (<<-EOF
    $name = 'default'; 
    if ($name -ne $null) {
      $pattern = ( '\\"?\\(?{0}\\)?\\"?\\s*{{?([0-9a-f-]+)}}?\\s*$' -f $name) ;
      $data = & "C:\\Program Files\\Oracle\\VirtualBox\\VBoxManage.exe" list vms | select-string -allmatches -pattern $pattern ;
    } else {
      $pattern = '\\"?\\(?[^"]+\\)?\\"?\\s*{{?([0-9a-f-]+)}}?\\s*$';
      $data = & "C:\\Program Files\\Oracle\\VirtualBox\\VBoxManage.exe" list vms | select-object -first 1| select-string -allmatches -pattern $pattern ; 
    }
    $uuid =  $data.Matches.Groups[1].Captures.Value ;

    $log = & "C:\\Program Files\\Oracle\\VirtualBox\\VBoxManage.exe" showvminfo $uuid --log 0 ;
    $log | Select-String -Pattern 'VT-x|AMD-V' |out-string;
    $log | Select-String -Pattern 'PATM=|RAW-MODE|CSAM=' |out-string;

  EOF
  ) do
    its(:stdout) { should contain 'nested paging and unrestricted guest' }
    its(:stdout) { should contain 'Using VT-x' }
    its(:stdout) { should contain 'RawRing1Enabled=false' }
  end

  describe command (<<-EOF
    $name = $null; 
    if ($name -ne $null) {
      $pattern = ( '\\"?\\(?{0}\\)?\\"?\\s*{{?([0-9a-f-]+)}}?\\s*$' -f $name) ;
      $data = & "C:\\Program Files\\Oracle\\VirtualBox\\VBoxManage.exe" list vms | select-string -allmatches -pattern $pattern ;
    } else {
      $pattern = '\\"?\\(?[^"]+\\)?\\"?\\s*{{?([0-9a-f-]+)}}?\\s*$';
      $data = & "C:\\Program Files\\Oracle\\VirtualBox\\VBoxManage.exe" list vms | select-object -first 1| select-string -allmatches -pattern $pattern ; 
    }
    $uuid =  $data.Matches.Groups[1].Captures.Value ;

    $log = & "C:\\Program Files\\Oracle\\VirtualBox\\VBoxManage.exe" showvminfo $uuid --log 0 ;
    $log | Select-String -Pattern 'VT-x|AMD-V' |out-string;
    $log | Select-String -Pattern 'PATM=|RAW-MODE|CSAM=' |out-string;

  EOF
  ) do
    its(:stdout) { should contain 'nested paging and unrestricted guest' }
    its(:stdout) { should contain 'Using VT-x' }
    its(:stdout) { should contain 'RawRing1Enabled=false' }
  end
end
