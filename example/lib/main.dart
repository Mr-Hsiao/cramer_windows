import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cramer_windows/cramer_windows.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cramer Windows Example',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(title: 'Cramer Windows Camera Example'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final MemberCardSaleLogsData _memberData = MemberCardSaleLogsData(
    firstName: '张',
    lastName: '三',
    cardNo: 'CARD123456',
    memberNo: 'MEM987654',
    certNo: '110101199001011234',
    certType: '身份证',
    gender: '男',
    birthday: '1990-01-01',
    phone: '13800138000',
    address: '北京市朝阳区某某街道1号',
    nationality: '中国',
    ethnicGroup: '汉族',
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text(
              '点击按钮打开相机:',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _openCamera(context),
              child: const Text('打开相机'),
            ),
            const SizedBox(height: 20),
            if (_memberData.photo != null)
              Column(
                children: [
                  const Text('已拍摄照片:', style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 10),
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        base64Decode(_memberData.photo!),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(child: Text('图片加载失败'));
                        },
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _openCamera(BuildContext context) {
    openCameraWindows(
      context: context,
      memberCardSaleLogsData: _memberData,
      dialogWidth: 900,
      dialogHeight: 640,
      uploadFunction: _mockUploadFunction,
      textBuilder: _buildText,
      buttonBuilder: _buildButton,
      verticalSpaceBuilder: _buildVerticalSpace,
      horizontalSpaceBuilder: _buildHorizontalSpace,
    );
  }

  // 模拟上传功能
  Future<void> _mockUploadFunction(MemberCardSaleLogsData data) async {
    debugPrint('照片已拍摄并准备上传');
    debugPrint('会员数据: ${data.firstName}${data.lastName}, 证件号: ${data.certNo}');
    
    // 显示成功消息
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('照片上传成功')),
    );
    
    // 更新UI显示拍摄的照片
    setState(() {});
  }

  // UI构建辅助函数
  Widget _buildText(String text, {Key? key, int? maxLines, double? w}) {
    return Container(
      width: 700,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        text,
        key: key,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Widget _buildButton(String text, {VoidCallback? onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(text),
    );
  }

  Widget _buildVerticalSpace(double height) {
    return SizedBox(height: height);
  }

  Widget _buildHorizontalSpace(double width) {
    return SizedBox(width: width);
  }
}