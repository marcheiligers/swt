require 'rbconfig'

module Swt

  X64_BIT_CPUS = %w(amd64 x86_64)
  AARCH64_CPUS = %w(aarch64 arm64)

  def self.jar_path
    @jar_path ||= File.expand_path(relative_jar_path, __FILE__)
  end

  def self.relative_jar_path
    case RbConfig::CONFIG["host_os"]
    when /darwin/i
      if x64_bit_cpu?
        '../../../vendor/swt/swt-osx64'
      elsif aarch64_cpu?
        '../../../vendor/swt/swt-osx-aarch64'
      else
        raise "Unsupported Mac CPU architecture: #{RbConfig::CONFIG["host_cpu"]}"
      end
    when /linux/i
      if x64_bit_cpu?
        '../../../vendor/swt/swt-linux64'
      elsif aarch64_cpu?
        '../../../vendor/swt/swt-linux-aarch64'
      else
        raise "Unsupported Linux CPU architecture: #{RbConfig::CONFIG["host_cpu"]}"
      end
    when /windows|mswin/i
      if x64_bit_cpu?
        '../../../vendor/swt/swt-win64'
      elsif aarch64_cpu?
        '../../../vendor/swt/swt-win-aarch64'
      else
        raise "Unsupported Windows CPU architecture: #{RbConfig::CONFIG["host_cpu"]}"
      end
    end
  end

  def self.x64_bit_cpu?
    X64_BIT_CPUS.include? RbConfig::CONFIG["host_cpu"]
  end

  def self.aarch64_cpu?
    AARCH64_CPUS.include? RbConfig::CONFIG["host_cpu"]
  end

  if File.exist?(jar_path + ".jar")
    require jar_path
  else
    raise "swt jar file required: #{jar_path}.jar"
  end
end
