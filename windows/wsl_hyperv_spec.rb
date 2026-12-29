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
  describe command (<<-EOF
    wsl.exe --status >$env:temp\\a.txt;
	get-content $env:temp\\a.txt -encoding Unicode | set-content $env:temp\\b.txt -encoding ascii;
    type $env:temp\\b.txt
  EOF
  ) do
    # its(:stdout) { should match /Kernel version:\s+[0-9.]+/ }
    # expected "D\x00e\x00f\x00a\x00u\x00l\x00t\x00 \x00D\x00i\x00s\x00t\x00r\x00i\x00b\x00u\x00t\x00i\x00o\x00n\x00...0v
	# \x00e\x00r\x00s\x00i\x00o\x00n\x00:\x00 \x005\x00.\x001\x000\x00.\x001\x006\x00\n\x00\n\x00\n\x00" to contain "Windows Subsystem for Linux"
    its(:stdout) { should match /Kernel version/ }
    its(:stdout) { should contain 'Windows Subsystem for Linux' }
    
    its(:stderr) { should be_empty }
    its(:exit_status) {should eq 0 }
  end
  describe command (<<-EOF
    wsl.exe --list >$env:temp\\a.txt;
	get-content $env:temp\\a.txt -encoding Unicode | set-content $env:temp\\b.txt -encoding ascii;
    type $env:temp\\b.txt
  EOF
  ) do
    its(:stdout) { should_not be_empty }
    its(:stderr) { should be_empty }
    its(:exit_status) {should eq 0 }
  end
end
