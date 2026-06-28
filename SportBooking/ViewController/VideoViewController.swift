//
//  VideoViewController.swift
//  SportBooking
//
//  Created by 张龙 on 2024/4/30.
//

import UIKit
import EZOpenSDKFramework

class VideoViewController: UIViewController {
    var url: String?
    var hubCoDevSerial: String?
    var deviceInfo: EZDeviceInfo?
    var cameraIndex = 0
    /// 半双工对讲是否开启
    var isPressed = false
    /// 此页面跳转到其他页面时，播放器是否在播放
    var isPlayingWhenJump = false
    /// 输入密码alert是否显示中，有时候会回调两次，导致弹出两个验证码弹出框，加此属性确保只会出现一次
    var isSetPasswordAlertShow = false
    /// 播放接收到的码流总大小
    var streamPrevious = 0
    /// 设备云台比例尺是否初始化过，如果是NO，接收到数据后需要初始化下
    var isDevicePtzAngleInited = false
    /// 播放器声音是否开启
    var isOpenSound = true
    /// 播放器是否在播放中
    var isPlaying = false
    /// 是否在启动对讲，开启预览的时候需要设置为NO
    var isStartingTalk = false
    /// 播放每秒接收码流大小定时器
    var playTimer: Timer?
    /// 录像定时器
    var recordTimer: Timer?
    /// 录像时长秒数
    var seconds: TimeInterval = 0
    /// 录像橙色圆点
    var orangeLayer: CALayer?
    /// 录像文件地址
    var filePath: String?
    /// 回放模式开关
    var replayMode = false
    /// 回放时的摄像头信息（提供 device_serial + channel_no）
    var replayCamera: Camera?
    /// 回放时的 NVR 录像文件（EZDeviceRecordFile）
    var replayDeviceFile: EZDeviceRecordFile?
    /// 预览播放器
    var player: EZPlayer?
    /// 对讲播放器
    var talkPlayer: EZPlayer?
    var streamPlayer: EZStreamPlayer?
    /// 播放加载进程UI
    var loadingView: HIKLoadView?
    /// 对讲开始提示框
    var voiceHud: MBProgressHUD?
    /// 播放视图正中间播放按钮
    private lazy var playerPlayButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 播放视图
    private lazy var playerView: UIView = {
        let view = UIView()
        return view
    }()
    var playerViewAspectContraint: NSLayoutConstraint?
    /// 封面图
    private lazy var coverImage: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    /// 工具栏(开始/暂停、声音、清晰度)
    private lazy var toolBar: UIView = {
        let view = UIView()
        return view
    }()
    /// 播放/暂停
    private lazy var playButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 声音开关
    private lazy var voiceButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 清晰度
    private lazy var qualityButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 预览每秒接收到的码流大小显示
    private lazy var emptyButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 放大
    private lazy var largeButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 放大返回
    private lazy var largeBackButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 播放视图下方视图
    private lazy var bottomView: UIView = {
        let view = UIView()
        return view
    }()
    /// 云台
    private lazy var controlButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 对讲
    private lazy var talkButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 截图
    private lazy var captureButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 录像
    private lazy var localRecordButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 云台操控父视图
    private lazy var ptzView: UIView = {
        let view = UIView()
        return view
    }()
    /// 云台操控圆盘
    private lazy var ptzControlButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 云台操控-上
    private lazy var ptzUpButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 云台操控-左
    private lazy var ptzLeftButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 云台操控-下
    private lazy var ptzDownButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 云台操控-右
    private lazy var ptzRightButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 云台视图顶部距离约束
    var ptzViewContraint: NSLayoutConstraint?
    /// 云台水平比例尺
    private lazy var horDashBoard: YSHorDashRadiusBoard = {
        let horDashBoard = YSHorDashRadiusBoard(frame: CGRect(x: UIScreen.main.bounds.width * 0.5 - 24, y: playerView.frame.maxY - 30, width: 56, height: 20), percent: 0.5)
        horDashBoard.autoresizingMask = [.flexibleTopMargin, .flexibleLeftMargin, .flexibleRightMargin]
        horDashBoard.isHidden = true
        return horDashBoard
    }()
    /// 云台垂直比例尺
    private lazy var verDashBoard: YSVerDashRadiusBoard = {
        let verDashBoard = YSVerDashRadiusBoard(frame: CGRect(x: 5, y: playerView.frame.height * 0.5 - 24, width: 20, height: 48), percent: 0)
        verDashBoard.autoresizingMask = [.flexibleTopMargin, .flexibleBottomMargin, .flexibleLeftMargin]
        verDashBoard.isHidden = true
        return verDashBoard
    }()
    /// 清晰度选择视图
    private lazy var qualityView: UIView = {
        let view = UIView()
        return view
    }()
    /// 清晰度-高清
    private lazy var highButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 清晰度-均衡
    private lazy var middleButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 清晰度-流畅
    private lazy var lowButton: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 录像计时时长显示Label
    private lazy var localRecordLabel: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 录像计时时长显示Label约束
    var localRecrodContraint: NSLayoutConstraint?
    /// 对讲父视图
    private lazy var talkView: UIView = {
        let view = UIView()
        return view
    }()
    /// 对讲视图顶部距离约束
    var talkViewContraint: NSLayoutConstraint?
    /// 对讲图片
    private lazy var speakImageView: UIImageView = {
        let imageView = UIImageView()
        return imageView
    }()
    /// 对讲变声视图
    private lazy var talkVoiceChangeView: UIView = {
        let view = UIView()
        return view
    }()
    /// 鱼眼设备模式矫正视图
    private lazy var fecView: UIView = {
        let view = UIView()
        return view
    }()
    /// 鱼眼矫正顶部距离
    var fecViewContraint: NSLayoutConstraint?
    /// 壁装
    private lazy var placeWallBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 底装
    private lazy var placeFloorBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 顶装
    private lazy var placeCeilingBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 4分屏
    private lazy var correct4PtzBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 5分屏
    private lazy var correct5PtzBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 全景5分屏
    private lazy var correctFull5PtzBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 维度拉伸
    private lazy var correctLatBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// ARC水平
    private lazy var correctARCHorBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// ARC垂直
    private lazy var correctARCVerBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 广角
    private lazy var correctWideAngleBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 180°全景
    private lazy var correct180Btn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 360°全景
    private lazy var correct360Btn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 柱状
    private lazy var correctCycBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    var fecCorrectTypeButtons: [UIButton]?
    /// 标题
    private lazy var largeTitleLabel: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 信息Label
    private lazy var messageLabel: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 云存储Label
    private lazy var cloudTip: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 云存储按钮
    private lazy var cloudBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    private lazy var streamPlayBtn: UIButton = {
        let button = UIButton(type: .system)
        return button
    }()
    /// 解码方式Label
    private lazy var currentHDStatus: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 取流方式展示Label
    private lazy  var streamTypeLabel: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 播放视图的父视图，可以通过手指捏合实现缩放
    private lazy var scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        return scrollView
    }()
    /// 放大倍数Label
    private lazy var zoomSizeLabel: UILabel = {
        let label = UILabel()
        return label
    }()
    /// 鱼眼设备矫正模式视图调整辅助类
    var fecViewLayoutHelper: FecViewLayoutHelper?
    /// 鱼眼安装模式
    var fecPlaceType: EZFecPlaceType = .none
    /// 鱼眼矫正模式
    var fecCorrectType: EZFecCorrectType = .typeNone
    /// 设备通道信息对象
    var cameraInfo: EZCameraInfo?

    deinit {
        print("VideoViewController deinit")
        if player != nil {
            EZOpenSDK.release(player!)
        }
        if talkPlayer != nil {
            EZOpenSDK.release(talkPlayer!)
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // 视图初始化设置
        setUI()

        if replayMode, let cam = replayCamera, let file = replayDeviceFile {
            // 回放模式：用 device_serial + channel_no 创建播放器，再播放 NVR 录像文件
            player = EZPlayer.createPlayer(withDeviceSerial: cam.device_serial, cameraNo: cam.channel_no)
            player?.delegate = self
            player?.setPlayerView(playerView)
            player?.startPlaybackFromDevice(file)
            navigationItem.title = "训练回放"
            return
        }

        // 1.创建播放器(一般开发者使用else分支里的player创建方式即可，前两种有需要再兼容)
        if url != nil {
            player = EZOpenSDK.createPlayer(withUrl: url!)
        } else if deviceInfo?.deviceType?.contains("CAS") ?? false { // hub
            cameraInfo = EZCameraInfo() // 兼容demo之前的业务逻辑，手动填充了cameraInfo，实际开发直接传入序列号和通道号生成EZPlayer即可
            cameraInfo!.deviceSerial = hubCoDevSerial
            cameraInfo!.cameraNo = cameraIndex
            player = EZOpenSDK.createPlayer(withDeviceSerial: cameraInfo!.deviceSerial, cameraNo: cameraInfo!.cameraNo)
        } else {
            // 没有通道信息，则取子设备信息；如果自己的设备没有挂载在网关下的话，不用考虑子设备
            let array = deviceInfo?.cameraInfo != nil ? deviceInfo?.cameraInfo : deviceInfo?.subDeviceInfo
            if let cameraInfo = array?[cameraIndex] as? EZCameraInfo {
                self.cameraInfo = cameraInfo
                player = EZOpenSDK.createPlayer(withDeviceSerial: cameraInfo.deviceSerial, cameraNo: cameraInfo!.cameraNo)
                talkPlayer = EZOpenSDK.createPlayer(withDeviceSerial: cameraInfo?.deviceSerial, cameraNo: cameraInfo.cameraNo)

                qualityButton.setTitle(EZBusinessTool.getDeviceQualityTitle(cameraInfo.videoLevel), for: .normal)
            }
        }
        // 2.配置播放器：设置代理，设置验证码，设置播放视图等配置
        player?.delegate = self
        talkPlayer?.delegate = self
        if cameraInfo!.cameraNo == 0 || deviceInfo?.deviceType?.contains("CAS") ?? false { // 不支持清晰度切换
            qualityButton.isHidden = true
        }
        // 判断设备是否加密，加密就从demo的归档文件中获取设备验证码填入到播放器的验证码接口里
        // 本demo将验证码存储于归档文件中，可根据自己业务需求自行更改
        if deviceInfo.isEncrypt {
            NSString *verifyCode = [[GlobalKit shareKit].deviceVerifyCodeBySerial objectForKey:self.deviceInfo.deviceSerial];
            [_player setPlayVerifyCode:verifyCode];
            [_talkPlayer setPlayVerifyCode:verifyCode];
        }
        player.setPlayerView(playerView) // 设置playView
        [_player setHDPriority:[kUserDefaults boolForKey:[NSString stringWithFormat:@"EZVideoPlayHardDecodingStatus_%@", self.deviceInfo.deviceSerial]]];// 设置解码方式
        // 3.开始播放
        playerStartRealPlay()

        /// 鱼眼设备专用设置，如果没有鱼眼设备，不需要如下代码
        setUIForFec()
        /// 鱼眼设备专用设置，如果没有鱼眼设备，不需要如上代码
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        ptzViewContraint.constant = bottomView.frame.size.height
        talkViewContraint.constant = fecViewContraint.constant = ptzViewContraint.constant

        // 如果预览的时候，跳转到了其他页面，isPlayingWhenJump会设置为YES。返回该页面时，需要重新开启预览
        if isPlayingWhenJump {
            playButton?.sendActions(for: .touchUpInside)
            isPlayingWhenJump = false
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)

        NSObject.cancelPreviousPerformRequests(withTarget: self, selector: #selector(hideQualityView), object: nil)

        // 结束本地录像
        if localRecordButton?.isSelected {
            [_player stopLocalRecordExt:^(BOOL ret) {
                NSLog(@"%d", ret);
                [_recordTimer invalidate];
                _recordTimer = nil;
                self.localRecordLabel.hidden = YES;
                [self saveRecordToPhotosAlbum:_filePath];
                _filePath = nil;
            }];
        }
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        // 结束playTimer定时器
        if playTimer != nil {
            playTimer?.invalidate()
            playTimer = nil
        }
        // 如果正在预览，停止预览
        if isPlaying {
            playButton?.sendActions(for: .touchUpInside)
        }
        // 如果存在对讲player，停止对讲
        if talkPlayer != nil {
            talkPlayer?.stopVoiceTalk()
        }
    }
    
    // MARK: - ValidateCode Methods 验证码检验

    /// 显示输入密码alert
    func showSetPassword() {
        [UIAlertController showAlertWithDeviceSerial:self.deviceInfo.deviceSerial confirmBlock:^(NSString * _Nonnull code) {
            if (!self.isStartingTalk) {// 预览时 & 输入密码后，开启预览
                [self.player setPlayVerifyCode:code];
                [self playerStartRealPlay];
            } else {// 对讲时 & 输入密码后，开启对讲
                [self.talkPlayer setPlayVerifyCode:code];
                [self.talkPlayer startVoiceTalk];
            }
            _isSetPasswordAlertShow = NO;
        } cancelBlock:^{
            _isSetPasswordAlertShow = NO;
        }];
        _isSetPasswordAlertShow = YES;
    }

    /// 显示密码错误alert
    func showRetry() {
        [UIAlertController showDeviceSerialRetryAlert:^{
            [self showSetPassword];
        }];
    }

    // MARK: - Action Methods 点击事件

    /// 暂停/播放Action
    @objc func playButtonClicked(_ sender: UIButton) {
        if isPlaying {
            // 暂停前获取最后一帧作为封面
            let image = player?.capturePicture(100)
            coverImage?.image = image

            playerPlayResult(isSuccess: false)
            playButton?.isEnabled = true
        } else {
            playerStartRealPlay()
        }
    }

    /// 声音控制Action
    @objc func voiceButtonClicked(_ sender: UIButton) {
        if isOpenSound {
            player?.closeSound()
            voiceButton?.setImage(UIImage(named: "preview_unvoice_btn"), for: .normal)
            voiceButton?.setImage(UIImage(named: "preview_unvoice_btn_sel"), for: .highlighted)
        } else {
            player?.openSound()
            voiceButton?.setImage(UIImage(named: "preview_voice_btn_sel"), for: .highlighted)
            voiceButton?.setImage(UIImage(named: "preview_voice_btn"), for: .normal)
        }
        isOpenSound = !isOpenSound
    }

    /// 清晰度列表显示Action
    @objc func qualityButtonClicked(_ sender: UIButton) {
        if qualityButton?.isSelected {
            qualityView?.isHidden = true
        } else {
            qualityView?.isHidden = false
            // 停留5s以后隐藏视频质量View.
            perform(#selector(hideQualityView), with: nil, afterDelay: 5)
        }
        qualityButton.selected = !qualityButton.selected
    }

    @objc func hideQualityView() {
        qualityButton?.isSelected = false
        qualityView?.isHidden = true
    }

    /// 清晰度切换Action
    @objc func qualitySelectedClicked(_ sender: UIButton) {
        closeTalkView(nil)

        var type: EZVideoLevelType = .low
        if sender == highButton {
            type = .high
        } else if sender == middleButton {
            type = .middle
        } else {
            type = .low
        }

        [MBProgressHUD showHUDAddedTo:self.view animated:YES];
        // 如果是正在播放时调用该接口，设置清晰度成功以后必须让EZPlayer调用stopRealPlay再调用startRealPlay重新取流才成完成画面清晰度的切换
        [EZOPENSDK setVideoLevel:_cameraInfo.deviceSerial
                        cameraNo:_cameraInfo.cameraNo
                      videoLevel:type
                      completion:^(NSError *error) {
            [MBProgressHUD hideHUDForView:self.view animated:YES];
            if (error) {
                [self.view makeToast:[NSString stringWithFormat:@"%@", error.description]];
                return;
            }
            [self playerStopRealPlay];

            _cameraInfo.videoLevel = type;

            NSString *qualityTitle;
            if (sender == self.highButton) {
                qualityTitle = NSLocalizedString(@"device_quality_high", @"高清");
            } else if (sender == self.middleButton) {
                qualityTitle = NSLocalizedString(@"device_quality_median", @"均衡");
            } else {
                qualityTitle = NSLocalizedString(@"device_quality_low", @"流畅");
            }
            [self.qualityButton setTitle:qualityTitle forState:UIControlStateNormal];

            self.qualityView.hidden = YES;
            [self playerStartRealPlay];
        }];
    }

    /** 竖屏->横屏Action */
    @objc func large(_ sender: UIButton) {
        /// 鱼眼设备专用设置，如果没有鱼眼设备，不需要如下代码
        if ([FecViewLayoutHelper isFecDevice:self.deviceInfo]) {
            [self fecViewShow];
            return;
        }
        /// 鱼眼设备专用设置，如果没有鱼眼设备，不需要如上代码
        [EZScreenOrientationTool landscape:self];
    }

    /** 横屏返回竖屏Action */
    @objc func largeBack(_ sender: UIButton) {
        [EZScreenOrientationTool portrait:self];
    }

    /** 云台控制-页面显示Action */
    @objc func ptzViewShow(_ sender: UIButton) {
        ptzView?.isHidden = false
        [self.bottomView bringSubviewToFront:self.ptzView];
        self.ptzControlButton.alpha = 0;
        [UIView animateWithDuration:0.3
                         animations:^{
                             self.ptzViewContraint.constant = 0;
                             self.ptzControlButton.alpha = 1.0;
                             [self.bottomView setNeedsUpdateConstraints];
                             [self.bottomView layoutIfNeeded];
                         }
                         completion:^(BOOL finished) {
                         }];
    }

    /** 云台控制-页面关闭Action */
    @objc func closePtzView(_ sender: UIButton) {
        [UIView animateWithDuration:0.3
                         animations:^{
                             self.ptzControlButton.alpha = 0.0;
                             self.ptzViewContraint.constant = self.bottomView.frame.size.height;
                             [self.bottomView setNeedsUpdateConstraints];
                             [self.bottomView layoutIfNeeded];
                         }
                         completion:^(BOOL finished) {
                             self.ptzControlButton.alpha = 0;
                             self.ptzView.hidden = YES;
                         }];
    }

    /** 云台控制-手指按下Action */
    @objc func ptzControlButtonTouchDown(_ sender: UIButton) {
        var command: EZPTZCommand = .left
        var imageName: String? = nil
        if sender == ptzLeftButton {
            horDashBoard.hidden = NO;
            command = .left
            imageName = "ptz_left_sel"
        } else if sender == ptzDownButton {
            verDashBoard.hidden = NO;
            command = .down
            imageName = "ptz_bottom_sel"
        } else if (sender == self.ptzRightButton) {
            horDashBoard.hidden = NO;
            command = .right
            imageName = "ptz_right_sel"
        } else {
            self.verDashBoard.hidden = NO;
            command = .up
            imageName = "ptz_up_sel"
        }
        [self.ptzControlButton setImage:[UIImage imageNamed:imageName] forState:UIControlStateDisabled];
        [EZOPENSDK controlPTZ:_cameraInfo.deviceSerial
                     cameraNo:_cameraInfo.cameraNo
                      command:command
                       action:EZPTZActionStart
                        speed:2
                       result:^(NSError *error) {
                            NSLog(@"error is %@", error);
                       }];
    }

    /** 云台控制-手指抬起Action */
    @objc func ptzControlButtonTouchUpInside(_ sender: UIButton) {
        var command: EZPTZCommand = .left
        if sender == ptzLeftButton {
            command = .left
        } else if sender == ptzDownButton {
            command = .down
        } else if sender == ptzRightButton {
            command = .right
        } else {
            command = .up
        }
        [self.ptzControlButton setImage:[UIImage imageNamed:@"ptz_bg"] forState:UIControlStateDisabled];
        [EZOPENSDK controlPTZ:_cameraInfo.deviceSerial
                     cameraNo:_cameraInfo.cameraNo
                      command:command
                       action:EZPTZActionStop
                        speed:3.0
                       result:^(NSError *error) {
                            self.horDashBoard.hidden = YES;
                            self.verDashBoard.hidden = YES;
                       }];
    }

    /** 对讲Action */
    @objc func talkButtonClicked(_ sender: UIButton) {
        NSInteger isSupportTalk = [EZBusinessTool isSupportTalk:self.deviceInfo cameraInfo:self.cameraInfo];
        if (isSupportTalk != 1 && isSupportTalk != 3 && isSupportTalk != 4) {
            [self.view makeToast:NSLocalizedString(@"not_support_talk", @"设备不支持对讲")
                        duration:1.5
                        position:@"center"];
            return;
        }

        EZWeak(self);
        [EZBusinessTool checkMicPermissionResult:^(BOOL enable) {
            EZStrong(self);
            dispatch_async(dispatch_get_main_queue(), ^{
                if (enable) {
                    if (!strongself.voiceHud) {
                        strongself.voiceHud = [MBProgressHUD showHUDAddedTo:self.view animated:YES];
                    }
                    strongself.voiceHud.labelText = NSLocalizedString(@"device_restart_talk", @"正在开启对讲，请稍候...");
                    strongself.isStartingTalk = YES;
                    NSString *verifyCode = [[GlobalKit shareKit].deviceVerifyCodeBySerial objectForKey:strongself.deviceInfo.deviceSerial];
                    if (verifyCode) {
                        [strongself.talkPlayer setPlayVerifyCode:verifyCode];
                    }
                    // 手表为qos对讲
                    if ([self.deviceInfo.category isEqualToString:@"KW1"]||[self.deviceInfo.deviceType isEqualToString:@"DS-3LHL10"]) {
                        [strongself.talkPlayer startVoiceTalkByQos];
                    } else {
                        [strongself.talkPlayer startVoiceTalk];

                        // 如需nvr对讲，调用该方法
    //                    [strongself.talkPlayer startVoiceTalkNeedVoiceChannel:YES];
                    }
                } else {
                    [strongself.view makeToast:NSLocalizedString(@"no_mic_permission", @"未开启麦克风权限")
                                      duration:1.5
                                      position:@"center"];
                }
            });
        }];
    }

    /// 半双工对讲Action
    @objc func talkPressed(_ sender: UIButton) {
        if !isPressed {
            speakImageView?.isHighlighted = true
            talkPlayer?.audioTalkPressed(true)
        } else {
            speakImageView?.isHighlighted = false
            talkPlayer?.audioTalkPressed(false)
        }
        isPressed = !isPressed
    }

    /// 对讲变声
    @objc func talkVoiceChangeClicked(_ sender: UIButton) {
        let tag = sender.tag
        [self.talkPlayer startVoiceChange:(EZVoiceChangeType)tag complete:^(BOOL ret, NSError *error) {
            if (ret) {
                [EZToast show:@"voice change success"];
            } else {
                [EZToast show:[NSString stringWithFormat:@"%ld", (long)error.code]];
            }
        }];
    }

    /// 对讲-页面关闭Action
    @objc func closeTalkView(_ sender: UIButton) {
        talkPlayer?.stopVoiceTalk()
        [UIView animateWithDuration:0.3
                         animations:^{
                             self.speakImageView.alpha = 0.0;
                             self.talkViewContraint.constant = self.bottomView.frame.size.height;
                             [self.bottomView setNeedsUpdateConstraints];
                             [self.bottomView layoutIfNeeded];
                         }
                         completion:^(BOOL finished) {
                             self.speakImageView.alpha = 0;
                             self.talkView.hidden = YES;
                         }];
    }

    /// 截图Action
    @objc func capture(_ sender: UIButton) {
        let image = player?.capturePicture(100)
        saveImageToPhotosAlbum(image)
    }

    /// 录像Action
    @objc func localButtonClicked(_ sender: UIButton) {
        // 结束本地录像
        if (self.localRecordButton.selected) {
            [_player stopLocalRecordExt:^(BOOL ret) {
                NSLog(@"%d", ret);
                [_recordTimer invalidate];
                _recordTimer = nil;
                self.localRecordLabel.hidden = YES;
                [self saveRecordToPhotosAlbum:_filePath];
                _filePath = nil;
            }];
        } else {
            // 开始本地录像
            _filePath = [NSString stringWithFormat:@"%@/%@.mp4", PATH_LocalRecord, [[NSDate date] formattedDateWithFormat:@"yyyyMMddHHmmss"]];
            [FCFileManager createFileAtPath:_filePath overwrite:YES];

            self.localRecordLabel.text = @"  00:00";

            if (!_recordTimer) {
                _recordTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(timerStart:) userInfo:nil repeats:YES];
            }

            [_player startLocalRecordWithPathExt:_filePath];

            self.localRecordLabel.hidden = NO;
            _seconds = 0;
        }
        self.localRecordButton.selected = !self.localRecordButton.selected;
    }

    /// 鱼眼设备模式矫正-页面显示Action
    func fecViewShow() {
        self.fecView.hidden = NO;
        BOOL supportWallType = [FecViewLayoutHelper getSupportInt:EZFecPlaceTypeWall deviceInfo:self.deviceInfo] > 0;
        BOOL supportFloorType = [FecViewLayoutHelper getSupportInt:EZFecPlaceTypeFloor deviceInfo:self.deviceInfo] > 0;
        BOOL supportCeilingType = [FecViewLayoutHelper getSupportInt:EZFecPlaceTypeCeiling deviceInfo:self.deviceInfo] > 0;
        self.placeWallBtn.hidden = !supportWallType;
        self.placeFloorBtn.hidden = !supportFloorType;
        self.placeCeilingBtn.hidden = !supportCeilingType;
        [self setFecCorrectTypeBtnsEnable:self.fecPlaceType];
        [self.bottomView bringSubviewToFront:self.fecView];
        [UIView animateWithDuration:0.3
                         animations:^{
                             self.fecViewContraint.constant = 0;
                             self.fecView.alpha = 1.0;
                             [self.bottomView setNeedsUpdateConstraints];
                             [self.bottomView layoutIfNeeded];
                         }
                         completion:^(BOOL finished) {
                         }];
    }

    /** 鱼眼矫正模式-页面关闭Action */
    @objc func closeFecView(_ sender: UIButton) {
        [UIView animateWithDuration:0.3
                         animations:^{
                             self.fecView.alpha = 0.0;
                             self.fecViewContraint.constant = self.bottomView.frame.size.height;
                             [self.bottomView setNeedsUpdateConstraints];
                             [self.bottomView layoutIfNeeded];
                         }
                         completion:^(BOOL finished) {
                             self.fecView.alpha = 0;
                             self.fecView.hidden = YES;
                         }];
    }

    /** 鱼眼设备安装模式Action */
    @objc func fecPlaceTypeAction(_ sender: UIButton) {
        UIButton *btn = (UIButton *)sender;
        self.fecPlaceType = (EZFecPlaceType)btn.tag;
        [self setFecCorrectTypeBtnsEnable:self.fecPlaceType];
    }

    /** 根据安装模式和能力集设置哪些矫正模式可用 */
    func setFecCorrectTypeBtnsEnable(fecPlaceType: EZFecPlaceType) {
        // 获取安装模式对应的能力集值
        int supportValue = [FecViewLayoutHelper getSupportInt:fecPlaceType deviceInfo:self.deviceInfo];
        [FecViewLayoutHelper setFecCorrectButtonsState:self.fecCorrectTypeButtons supportValue:supportValue];
    }

    /** 鱼眼设备矫正模式Action */
    @objc func fecCorrectTypeAction(_ sender: UIButton) {
        UIButton *btn = (UIButton *)sender;
        // storyboard中给每个矫正模式按钮配置好了tag值，tag=该矫正模式枚举值
        self.fecCorrectType = (EZFecCorrectType)btn.tag;
        [self.fecViewLayoutHelper openFecCorrect:self.fecCorrectType fecPlaceType:self.fecPlaceType];
    }

    /** 跳转云存储Action */
    @objc func clickCloudBtn(_ sender: UIButton) {
        isPlayingWhenJump = isPlaying
        [EZOPENSDK openCloudPage:self.deviceInfo.deviceSerial channelNo:_cameraInfo.cameraNo];
    }

    /// 录像时长显示 & 橙色圆点显示/隐藏
    /// 此处的录像时长并不准确。因为如果预览画面因为网络原因卡住了，就无法录制了，但是计时器还是在走的
    func timerStart(_ timer: Timer) {
        NSInteger currentTime = ++_seconds;
        self.localRecordLabel.text = [NSString stringWithFormat:@"  %02d:%02d", (int)currentTime/60, (int)currentTime % 60];
        if (!_orangeLayer) {
            _orangeLayer = [CALayer layer];
            _orangeLayer.frame = CGRectMake(10.0, 8.0, 8.0, 8.0);
            _orangeLayer.backgroundColor = [UIColor dd_hexStringToColor:@"0xff6000"].CGColor;
            _orangeLayer.cornerRadius = 4.0f;
        }
        if (currentTime % 2 == 0) {
            [_orangeLayer removeFromSuperlayer];
        } else {
            [self.localRecordLabel.layer addSublayer:_orangeLayer];
        }
    }

    // MARK: - Private Methods 其他私有方法

    /// 播放器开始播放
    func playerStartRealPlay() {
        isStartingTalk = false
        playButton?.setImage(UIImage(named: "preview_stopplay_btn"), for: .normal)
        playButton?.setImage(UIImage(named: "preview_stopplay_btn_sel"), for: .highlighted)
        playerPlayButton?.isHidden = true
        messageLabel?.isHidden = true
        [self.loadingView startSquareClcokwiseAnimation];
        player?.startRealPlay()
        _playTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 target:self selector:@selector(showStreamFlow) userInfo:nil repeats:YES];
    }

    /// 播放器停止播放
    func playerStopRealPlay() {
        player?.stopRealPlay()
        playTimer?.invalidate()
        playTimer = nil
        streamPrevious = 0
    }

    /// 播放器播放 成功 / 失败
    func playerPlayResult(isSuccess: Bool) {
        [self.loadingView stopSquareClockwiseAnimation];// 停止加载
        self.controlButton.enabled = isSuccess && [EZBusinessTool isSupportPTZ:self.deviceInfo cameraInfo:self.cameraInfo];
        self.talkButton.enabled = [EZBusinessTool isSupportTalk:self.deviceInfo cameraInfo:self.cameraInfo];// 未在预览时也能发起对讲
        self.captureButton.enabled = isSuccess;// 截图按钮
        self.localRecordButton.enabled = isSuccess;// 录像按钮
        self.playerPlayButton.hidden = isSuccess;// 播放器正中间播放按钮
        self.coverImage.hidden = isSuccess;
        // 播放器左下角播放按钮设置
        self.playButton.enabled = isSuccess;
        NSString *normalImageName = isSuccess ? @"preview_stopplay_btn" : @"preview_play_btn";
        NSString *highlightImageName = isSuccess ? @"preview_stopplay_btn_sel" : @"preview_play_btn_sel";
        [self.playButton setImage:[UIImage imageNamed:normalImageName] forState:UIControlStateNormal];
        [self.playButton setImage:[UIImage imageNamed:highlightImageName] forState:UIControlStateHighlighted];

        _isPlaying = isSuccess;
        if (!isSuccess) {
            [self playerStopRealPlay];
        }
    }

    /// 显示预览每秒接收到的码流大小
    func showStreamFlow() {
        let streamCurrent = player?.getStreamFlow()
        CGFloat dif = (streamCurrent-_streamPrevious)/1024.0;
        _streamPrevious = streamCurrent;
        if (dif < 0) {
            return;
        }

        NSString *fromatStr = @"%.1f k/s";
        if (dif > 1024) {
            dif = dif/1024;
            fromatStr = @"%.1f MB/s";
        }
        [_emptyButton setTitle:[NSString stringWithFormat:fromatStr, dif] forState:UIControlStateNormal];
    }

    /** 显示解码方式 */
    func showDecodeStatus() {
        switch ([self.player getHDPriorityStatus]) {
            case 1:
                self.currentHDStatus.hidden = NO;
                self.currentHDStatus.text = @"decode type: soft";
                break;
            case 2:
                self.currentHDStatus.hidden = NO;
                self.currentHDStatus.text = @"decode type: hard";
                break;
            default:
                break;
        }
    }

    /** 显示取流方式 */
    func showStreamFetchType() {
        let type = player?.getStreamFetchType() ?? 0
        if type >= 0 {
            streamTypeLabel?.isHidden = false
            self.streamTypeLabel.text = [EZBusinessTool getStreamType:type];
        }
    }

    /// 将图片保存到相册
    func saveImageToPhotosAlbum(_ savedImage: UIImage?) {
        PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
        if (status == PHAuthorizationStatusNotDetermined) {
            [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
                if (status == PHAuthorizationStatusAuthorized) {
                    UIImageWriteToSavedPhotosAlbum(savedImage, self, @selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:), NULL);
                }
            }];
        } else {
            if (status == PHAuthorizationStatusAuthorized) {
                UIImageWriteToSavedPhotosAlbum(savedImage, self, @selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:), NULL);
            }
        }
    }

    /// 将录像保存到相册
    func saveRecordToPhotosAlbum(path: String?) {
        if (!path) {
            return;
        }
        PHAuthorizationStatus status = [PHPhotoLibrary authorizationStatus];
        if (status == PHAuthorizationStatusNotDetermined) {
            [PHPhotoLibrary requestAuthorization:^(PHAuthorizationStatus status) {
                if (status == PHAuthorizationStatusAuthorized) {
                    UISaveVideoAtPathToSavedPhotosAlbum(path, self, @selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:), NULL);
                }
            }];
        } else {
            if (status == PHAuthorizationStatusAuthorized) {
                UISaveVideoAtPathToSavedPhotosAlbum(path, self, @selector(imageSavedToPhotosAlbum:didFinishSavingWithError:contextInfo:), NULL);
            }
        }
    }

    // 指定回调方法
    func imageSavedToPhotosAlbum:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
        NSString *message = nil;
        if (!error) {
            message = NSLocalizedString(@"device_save_gallery", @"已保存至手机相册");
        } else {
            message = [error description];
        }
        [EZToast show:message];
    }

    // MARK: - Stream Player

    @objc func clickStreamBtn(_ sender: UIButton) {
        sender.isSelected = !sender.isSelected
        if sender.isSelected {
            self.streamPlayer = [EZStreamPlayer createPlayerWithDeviceSerial:self.deviceInfo.deviceSerial cameraNo:self.cameraInfo.cameraNo];
            self.streamPlayer.delegate = self;

            NSString *verifyCode = [[GlobalKit shareKit].deviceVerifyCodeBySerial objectForKey:self.deviceInfo.deviceSerial];
            [self.streamPlayer setVerifyCode:verifyCode];
            [self.streamPlayer startRealPlay];
        } else {
            [self.streamPlayer stopRealPlay];
            [self.streamPlayer destoryPlayer];
            self.streamPlayer = nil;
        }
    }

    // MARK: - UI

    func setUI() {
        ptzView?.isHidden = true
        talkView?.isHidden = true
        fecView?.isHidden = true
        largeBackButton?.isHidden = true

        if replayMode {
            ptzView?.isHidden = true
            talkButton?.isHidden = true
            controlButton?.isHidden = true
            localRecordButton?.isHidden = true
        }

        NSArray *array = self.deviceInfo.cameraInfo ? self.deviceInfo.cameraInfo : self.deviceInfo.subDeviceInfo;
        EZCameraInfo *cameraInfo = [array dd_objectAtIndex:_cameraIndex];
        if (self.deviceInfo.cameraInfo.count > 1) {
            self.title = [NSString stringWithFormat:@"Camera %ld", (long)cameraInfo.cameraNo];
        } else {
            self.title = _deviceInfo.deviceName;
        }
        largeTitleLabel?.text = title
        hidenWatchFunc()

        controlButton?.isen = NO;
        talkButton?.enabled = NO;
        captureButton?.enabled = NO;
        localRecordButton?.enabled = NO;

        [self.controlButton dd_centerImageAndTitle];
        [self.talkButton dd_centerImageAndTitle];
        [self.captureButton dd_centerImageAndTitle];
        [self.localRecordButton dd_centerImageAndTitle];

        if (!_loadingView) {
            _loadingView = [[HIKLoadView alloc] initWithHIKLoadViewStyle:HIKLoadViewStyleSqureClockWise];
        }
        [self.view insertSubview:_loadingView aboveSubview:self.playerView];
        [_loadingView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(@14);
            make.centerX.mas_equalTo(self.playerView.mas_centerX);
            make.centerY.mas_equalTo(self.playerView.mas_centerY);
        }];
        [self.voiceButton setImage:[UIImage imageNamed:@"preview_unvoice_btn_sel"] forState:UIControlStateHighlighted];
        [self addLine];

        self.localRecordLabel.layer.borderColor = [UIColor whiteColor].CGColor;
        self.localRecordLabel.layer.cornerRadius = 12.0f;
        self.localRecordLabel.layer.borderWidth = 1.0f;
        self.localRecordLabel.clipsToBounds = YES;
        self.playButton.enabled = NO;
    #ifdef EZVIZ_OPEN_DEMO
        self.talkVoiceChangeView.hidden = NO;// 对讲变声支持国内，不支持海外
    #endif

        self.scrollView.minimumZoomScale = MinimumZoomScale;
        self.scrollView.maximumZoomScale = MaximumZoomScale;
        self.scrollView.backgroundColor = [UIColor clearColor];
        self.scrollView.delegate = self;
        self.scrollView.showsHorizontalScrollIndicator = NO;
        self.scrollView.showsVerticalScrollIndicator = NO;
        self.scrollView.userInteractionEnabled = YES;
        self.scrollView.multipleTouchEnabled = YES;
        self.scrollView.pagingEnabled = NO;

        DISPATCH_AFTER(0.1, ^{
            [self.view addSubview:self.horDashBoard];
            [self.view addSubview:self.verDashBoard];
        });
    }

    /** 鱼眼设备专用设置 */
    func setUIForFec() {
        if ([FecViewLayoutHelper isFecDevice:self.deviceInfo]) {
            // 鱼眼设备显示"查看模式" & 调整画面比例为1:1
            [self.largeButton setImage:[UIImage imageNamed:@"view_type_gray"] forState:UIControlStateNormal];// 鱼眼设备不支持全屏，把图标改成查看模式图标
            [self.largeButton setImage:[UIImage imageNamed:@"view_type"] forState:UIControlStateHighlighted];
            self.fecPlaceType = EZFecPlaceTypeCeiling;// demo中默认顶装
            self.fecCorrectType = EZFecCorrectTypeFish;// demo中默认鱼眼（原始码流）
            self.fecCorrectTypeButtons = @[self.correct4PtzBtn, self.correct5PtzBtn, self.correctFull5PtzBtn,
                                           self.correctLatBtn, self.correctARCHorBtn, self.correctARCVerBtn,
                                           self.correctWideAngleBtn, self.correct180Btn, self.correct360Btn,
                                           self.correctCycBtn];
            // 先创建helper，ptz1PlayView创建的时候需要使用helper
            self.fecViewLayoutHelper = [[FecViewLayoutHelper alloc] init];
            self.fecViewLayoutHelper.scrollView = self.scrollView;
            self.fecViewLayoutHelper.playerView = self.playerView;
            self.fecViewLayoutHelper.player = self.player;
            self.fecViewLayoutHelper.playerViewAspectContraint = self.playerViewAspectContraint;
            [self.fecViewLayoutHelper setPlayViewAspectRadioWith1V1];

            [self.scrollView addSubview:self.fecViewLayoutHelper.ptz1PlayView];
            [self.scrollView addSubview:self.fecViewLayoutHelper.ptz2PlayView];
            [self.scrollView addSubview:self.fecViewLayoutHelper.ptz3PlayView];
            [self.scrollView addSubview:self.fecViewLayoutHelper.ptz4PlayView];
            [self.scrollView addSubview:self.fecViewLayoutHelper.ptz5PlayView];
            [self.scrollView addSubview:self.fecViewLayoutHelper.ptz6PlayView];
        }
    }

    func addLine() {
        for (UIView *view in self.toolBar.subviews) {
            if ([view isKindOfClass:[UIImageView class]]) {
                [view removeFromSuperview];
            }
        }
        CGFloat averageWidth = [UIScreen mainScreen].bounds.size.width/5.0;
        UIImageView *lineImageView1 = [UIView dd_instanceVerticalLine:20 color:[UIColor grayColor]];
        lineImageView1.frame = CGRectMake(averageWidth, 7, lineImageView1.frame.size.width, lineImageView1.frame.size.height);
        [self.toolBar addSubview:lineImageView1];
        UIImageView *lineImageView2 = [UIView dd_instanceVerticalLine:20 color:[UIColor grayColor]];
        lineImageView2.frame = CGRectMake(averageWidth * 2, 7, lineImageView2.frame.size.width, lineImageView2.frame.size.height);
        [self.toolBar addSubview:lineImageView2];
        UIImageView *lineImageView3 = [UIView dd_instanceVerticalLine:20 color:[UIColor grayColor]];
        lineImageView3.frame = CGRectMake(averageWidth * 3, 7, lineImageView3.frame.size.width, lineImageView3.frame.size.height);
        [self.toolBar addSubview:lineImageView3];
        UIImageView *lineImageView4 = [UIView dd_instanceVerticalLine:20 color:[UIColor grayColor]];
        lineImageView4.frame = CGRectMake(averageWidth * 4, 7, lineImageView4.frame.size.width, lineImageView4.frame.size.height);
        [self.toolBar addSubview:lineImageView4];
    }

    func hidenWatchFunc() {
        if ([self.deviceInfo.category isEqualToString:@"KW1"]) {
            self.qualityButton.alpha = 0.5;
            self.cloudBtn.alpha = 0.5;
            self.talkButton.alpha = 0.5;
            self.controlButton.alpha = 0.5;
            self.cloudTip.alpha = 0.5;

            self.qualityButton.userInteractionEnabled = NO;
            self.cloudBtn.userInteractionEnabled = NO;
            self.talkButton.userInteractionEnabled = NO;
            self.controlButton.userInteractionEnabled = NO;
            self.cloudTip.userInteractionEnabled = NO;
        }
    }
}

extension VideoViewController: EZPlayerDelegate {
    /// 播放器播放失败消息回调
    func player(_ player: EZPlayer!, didPlayFailed error: (any Error)!) {
        print("player: \(player), didPlayFailed: \(error)")
        if player == self.player {
            playerPlayResult(isSuccess: false)
            playerPlayButton?.isHidden = true
            playButton?.isEnabled = true
        } else {
            talkPlayer.stopVoiceTalk()
            [self.voiceHud hide:YES];
            [UIView animateWithDuration:0.3
                             animations:^{
                                 self.talkViewContraint.constant = self.bottomView.frame.size.height;
                                 [self.bottomView setNeedsUpdateConstraints];
                                 [self.bottomView layoutIfNeeded];
                             }
                             completion:^(BOOL finished) {
                                 self.speakImageView.alpha = 0;
                                 self.talkView.hidden = YES;
                             }];
        }
        // 如果是需要验证码或者是验证码错误
        if (error.code == EZ_SDK_NEED_VALIDATECODE) {
            if (!_isSetPasswordAlertShow) {
                [self showSetPassword];
            }
        } else if (error.code == EZ_SDK_VALIDATECODE_NOT_MATCH) {
            [self showRetry];
        } else if (error.code == EZ_SDK_NOT_SUPPORT_TALK) {
            [EZToast show:[NSString stringWithFormat:@"%@(%d)",NSLocalizedString(@"not_support_talk", @"设备不支持对讲"), (int)error.code]];
            [self.voiceHud hide:YES];
        } else {
            [EZToast show:[NSString stringWithFormat:@"error code is %d", (int)error.code]];
            if ([player isEqual:_player]) {
                self.messageLabel.text = [NSString stringWithFormat:@"%@(%d)",NSLocalizedString(@"device_play_fail", @"播放失败"), (int)error.code];
                self.messageLabel.hidden = NO;
            } else {

            }
        }
    }

    /// 播放器播放成功消息回调
    func player(_ player: EZPlayer!, didReceivedMessage messageCode: Int) {
        NSLog(@"player: %@, didReceivedMessage: %d", player, (int)messageCode);
        if (messageCode == PLAYER_REALPLAY_START) {
            // 1.视图状态设置
            [self playerPlayResult:YES];
            self.messageLabel.hidden = YES;
            // 2.设置解码状态 & 取流方式UI
            [self showDecodeStatus];
            [self showStreamFetchType];
            NSLog(@"GetInnerPlayerPort:%d", [self.player getInnerPlayerPort]);
            NSLog(@"GetStreamFetchType:%d", [self.player getStreamFetchType]);
            // 3.声音设置
            if (!_isOpenSound) {
                [_player closeSound];
            }
            /// 鱼眼设备专用设置，如果没有鱼眼设备，不需要如下代码
            if ([FecViewLayoutHelper isFecDevice:self.deviceInfo]) {// 鱼眼设备预览矫正模式下会隐藏playerView，重新开启预览时需要重置。
                [self.fecViewLayoutHelper openFecCorrect:self.fecCorrectType fecPlaceType:self.fecPlaceType];
            }
            /// 鱼眼设备专用设置，如果没有鱼眼设备，不需要如上代码
        } else if (messageCode == PLAYER_VOICE_TALK_START) {
            self.messageLabel.hidden = YES;
            /**
             非国标设备需要关闭播放器player的声音，设备和手机对讲都是通过talkPlayer来传输音频数据的，所以需要关闭player播放器的声音，避免干扰(萤石设备都是萤石协议，属于非国标设备)
             国标设备不能关闭。国标设备taklPlayer只负责采集手机端的声音，设备端的声音是通过player来播放的 */
            if (self.deviceInfo.devProtoEnum == 0) {
                [_player closeSound];
            }
            [self.voiceHud hide:YES];
            [self.bottomView bringSubviewToFront:self.talkView];
            self.talkView.hidden = NO;
            self.speakImageView.alpha = 0;
            NSInteger isSupportTalk = [EZBusinessTool isSupportTalk:self.deviceInfo cameraInfo:self.cameraInfo];
            self.speakImageView.highlighted = (isSupportTalk == 1);
            self.speakImageView.userInteractionEnabled = (isSupportTalk == 3);
            [UIView animateWithDuration:0.3
                             animations:^{
                                 self.talkViewContraint.constant = 0;
                                 self.speakImageView.alpha = 1.0;
                                 [self.bottomView setNeedsUpdateConstraints];
                                 [self.bottomView layoutIfNeeded];
                             }
                             completion:^(BOOL finished) {
                             }];
        } else if (messageCode == PLAYER_VOICE_TALK_END) {
            // 对讲结束开启声音
            if (_isOpenSound) {
                [_player openSound];
            }
        } else if (messageCode == PLAYER_NET_CHANGED) {
            [self playerStopRealPlay];
            [self playerStartRealPlay];
        }
    }

    /// 设备云台角度数据回调
    func player(_ player: EZPlayer!, didReceivedDevicePtzAngleInfo info: EZDevicePtzAngleInfo!) {
        if (!self.horDashBoard.hidden || !self.verDashBoard.hidden) {
            [self.horDashBoard updatePercent:[info horCurAngPercent] isSupportNoLimit:NO];
            [self.verDashBoard updatePercent:[info verCurAngPercent] animated:NO];
        }
        if (!isDevicePtzAngleInited) {
            isDevicePtzAngleInited = YES;
            [self.horDashBoard updatePercent:[info horCurAngPercent] isSupportNoLimit:NO];
            [self.verDashBoard updatePercent:[info verCurAngPercent] animated:NO];
        }
    }


    /** 智能门锁开门token */
    func player:(EZPlayer *)player playPrivateTokenInfo:(EZPMPlayPrivateTokenInfo *)tokenInfo {
        print("token--->\(tokenInfo.token)")
    }
}


extension VideoViewController: EZStreamPlayerDelegate {
    func streamPlayer(_ player: EZStreamPlayer, didPlayFailed error: any Error) {
        DispatchQueue.main.async {
            self.streamPlayBtn?.isSelected = false
            HUD.show(status: .error, subtitle: "ErrorCode:\((error as NSError).code)")
        }

        streamPlayer?.stopRealPlay()
        streamPlayer?.destoryPlayer()
        streamPlayer = nil
    }

    func streamPlayer(_ player: EZStreamPlayer, didReceivedMessage msgType: EZStreamPlayerMsgType) {
        DispatchQueue.main.async {
            var msg = "\(msgType)"
            switch msgType {
                case EZStreamPlayerMsgTypeRealPlayStart:
                    msg = "开启预览成功"
                 case EZStreamPlayerMsgTypeRealPlayClose:
                    msg = "关闭预览成功"
                 case EZStreamPlayerMsgTypePlayBackStart:
                    msg = "开启设备回放成功"
                 case EZStreamPlayerMsgTypePlayBackClose:
                    msg = "关闭设备回放成功"
                default:
                    break
            }
            HUD.show(status: .none, subtitle: msg)
        }
    }

    func streamPlayer(_ player: EZStreamPlayer, didReceivedData dataType: EZStreamDataType, data: UnsafeMutablePointer<Int8>, length dataLength: Int32) {
        if dataType == EZStreamDataTypeHeader {
            DispatchQueue.main.async {
                HUD.show(status: .none, subtitle: "开始写入文件")
            }
        } else if dataType == EZStreamDataTypeStreamEnd {
            DispatchQueue.main.async {
                self.streamPlayBtn?.isSelected = false
            }

            streamPlayer?.stopDevicePlayback()
            streamPlayer?.destoryPlayer()
            streamPlayer = nil
        }
    }
}


extension VideoViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        return playerView
    }

    func scrollViewDidZoom(_ scrollView: UIScrollView) {
        if scrollView.zoomScale > 1 {
            zoomSizeLabel?.text = String(format: "%0.1fX", scrollView.zoomScale)
            zoomSizeLabel?.isHidden = false
            return
        }
        zoomSizeLabel?.isHidden = true
    }
}
