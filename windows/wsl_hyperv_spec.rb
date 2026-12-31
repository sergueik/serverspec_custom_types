if File.exists?( 'spec/windows_spec_helper.rb')
  # Copyright (c) Serguei Kouzmine
  require_relative '../windows_spec_helper'
end

context 'Services' do
  describe service('WslService') do
    it { should_not be_installed }
  end
  describe service('LxssManager') do
    #  expected Service "LxssManager" to respond to `stopped?`
    # it { should be_stopped }
    it { should have_start_mode 'Manual' }
    it { should_not be_enabled  }
    it { should have_property({ 'StartName' => 'LocalSystem' }) }
  end
  # P9Rdr is KERNEL_DRIVER  
end
context 'Registry keys' do
  describe command(<<-EOF
    (get-childitem -path 'HKLM:\\SYSTEM\\CurrentControlSet\\Services' | where-object { $_.PSChildName -in @( 'LxssManager', 'P9Rdr') }).Count
  EOF
  ) do
    its(:stdout) { should contain '2' }
  end	
  describe command(<<-EOF
    get-item -path HKCU:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Lxss
  EOF
  ) do
    its(:stdout) { should contain '2' }
  end	
  describe command(<<-EOF
    (get-childitem -path HKCU:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Lxss).count -gt 0	
  EOF
  ) do
    its(:stdout) { should contain 'True' } 
  end	
  describe command(<<-EOF
	get-itemproperty -path HKCU:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Lxss -name  DefaultDistribution
  EOF
  ) do
      its(:stdout) { should_not be_empty }
  end	
end

context 'Wsl' do

  describe command('C:\\Windows\\System32\\wsl.exe --status') do
    #its(:stderr) { should be_empty }
    #its(:exit_status) {should eq 0 }
  end
    # its(:stdout) { should match /Kernel version:\s+[0-9.]+/ }
    # expected "D\x00e\x00f\x00a\x00u\x00l\x00t\x00 \x00D\x00i\x00s\x00t\x00r\x00i\x00b\x00u\x00t\x00i\x00o\x00n\x00...0v
	# \x00e\x00r\x00s\x00i\x00o\x00n\x00:\x00 \x005\x00.\x001\x000\x00.\x001\x006\x00\n\x00\n\x00\n\x00" to contain "Windows Subsystem for Linux"
    # $test = $text[0]
	# Default Distribution: Alpine
	# $a = [System.Text.Encoding]::Unicode.GetBytes($test)
    # $a.count
    # 224
    # $test.length
    # 112
	# $test2 = [System.Text.Encoding]::ASCII.GetString($a)
    # $test2.length
    # 224
	# $b= ($a | where-object {$_ -ne 0} ); $b.length
	# 28
	# $test3 = [System.Text.Encoding]::ASCII.GetString($b)
	# Default Distribution: Alpine
  describe command (<<-EOF
    $text = & wsl.exe --status | 
	foreach-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Encoding]::Unicode.GetBytes($_) | 
	where-object {$_ -ne 0}  )) } ;	
	Write-output ($text -join [char]10);
  EOF
  ) do
    its(:stdout) { should contain 'Kernel version' }
    its(:stdout) { should contain 'Windows Subsystem for Linux' }
  end
  # #< CLIXML
  # <Objs Version="1.1.0.1" xmlns="http://schemas.microsoft.com/powershell/2004/04"><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><S S="Error">Exception calling "GetString" with "1" argument(s): "Array cannot be null._x000D__x000A_</S><S S="Error">Parameter name: bytes"_x000D__x000A_</S><S S="Error">At line:2 char:19_x000D__x000A_</S><S S="Error">+ ... ch-object { [System.Text.Encoding]::ASCII.GetString(([System.Text.Enc ..._x000D__x000A_</S><S S="Error">+                 ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~_x000D__x000A_</S><S S="Error">    + CategoryInfo          : NotSpecified: (:) [], MethodInvocationException_x000D__x000A_</S><S S="Error">    + FullyQualifiedErrorId : ArgumentNullException_x000D__x000A_</S><S S="Error"> _x000D__x000A_</S><Obj S="progress" RefId="0"><TN RefId="0"><T>System.Management.Automation.PSCustomObject</T><T>System.Object</T></TN><MS><I64 N="SourceId">1</I64><PR N="Record"><AV>Preparing modules for first use.</AV><AI>0</AI><Nil /><PI>-1</PI><PC>-1</PC><T>Completed</T><SR>-1</SR><SD> </SD></PR></MS></Obj></Objs>

end
