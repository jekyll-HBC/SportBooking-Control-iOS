// EZSimulatorStubs.swift
// 模拟器桩类——仅在 Simulator 编译时生效，让 EZOpenSDKFramework（设备专用）不参与链接。
// 真机编译时此文件内容完全忽略，由 EZOpenSDKFramework 提供真实实现。

#if targetEnvironment(simulator)
import Foundation

/// Stub for EZDeviceRecordFile (normally from EZOpenSDKFramework)
final class EZDeviceRecordFile: NSObject {}
#endif
