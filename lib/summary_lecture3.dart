import 'dart:io';
import 'package:path_provider/path_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter/services.dart';
import 'dart:async'; // StreamSubscription을 위해 추가
import 'dart:typed_data';
import 'database_helper.dart';
import 'home.dart';
import 'constants.dart';
import 'ad_helper.dart';
import 'ad_state.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'config.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

// 학습노트 데이터 (기존과 동일)
final Map<String, Map<String, dynamic>> studyNotes = {
  "1. UML 모델링 핵심 및 다이어그램 활용": {
    'description':
        '''- UML은 시스템의 구조(정적)‧행위를(동적) 시각화·문서화·소통하기 위한 국제 표준 모델링 언어이다.
- 정적 다이어그램: 클래스, 컴포넌트, 배치, 패키지 등 – 요소(속성·연관·일반화 등)와 구조를 기술한다.
- 동적 다이어그램: 순차(Sequence), 상태(State), 활동(Activity), 유스케이스(Use-Case) 등 – 시간 흐름·행위를 기술한다.
- 순차 다이어그램은 객체 간 메시지를 시간순으로 표현해 시스템의 ‘동적’ 측면을 설명한다(정적 모델링 도구가 아님).
- 유스케이스 다이어그램에서는 사람·외부 시스템을 모두 ‘액터’로 표현하며 관계는 Association, Include, Extend, Generalization만 존재한다(구체화, 구현 등은 포함되지 않음).
- 의존(Dependency)·실체화(Realization)·일반화(Generalization) 등의 관계 표기를 이해하면 설계 의도를 명확히 전달할 수 있다.
- 모델 간 영향(상위 산출물이 후속 모델 작성에 직접 영향)과 미래 시스템 예측‧유추 기능이 모델링의 핵심 가치다.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 12},
      {'date': '2021년 3월', 'question_id': 14},
      {'date': '2021년 3월', 'question_id': 19},
      {'date': '2021년 5월', 'question_id': 12},
      {'date': '2021년 5월', 'question_id': 14},
      {'date': '2021년 5월', 'question_id': 15},
      {'date': '2021년 5월', 'question_id': 19},
      {'date': '2021년 8월', 'question_id': 12},
      {'date': '2021년 8월', 'question_id': 16},
      {'date': '2021년 8월', 'question_id': 2},
      {'date': '2022년 3월', 'question_id': 11},
      {'date': '2022년 3월', 'question_id': 7},
      {'date': '2022년 3월', 'question_id': 8},
      {'date': '2022년 4월', 'question_id': 18},
      {'date': '2022년 4월', 'question_id': 19},
      {'date': '2022년 4월', 'question_id': 1},
      {'date': '2022년 4월', 'question_id': 4},
    ],
  },
  "2. 객체지향 기본 개념 ‑ 클래스, 객체, 캡슐화, 상속, 다형성": {
    'description':
        '''- 클래스(Class): 동일·유사 객체의 공통 속성과 연산을 추상화한 설계도.
- 객체(Object/Instance): 식별자(ID), 상태(State), 행위(Behavior)를 지닌 실행 시점 구체체.
- 캡슐화·정보 은닉: 데이터와 연산을 하나의 논리 단위로 묶고(private 등으로) 내부 구현을 숨겨 외부 결합도를 낮춘다.
- 상속(Inheritance): 상위 클래스 속성·연산을 하위 클래스가 물려받아 재사용성과 계층 구조 파악성을 높인다.
- 다형성(Polymorphism): 동일 메시지에 대해 객체 타입별로 다른 행위(오버라이딩), 같은 이름·다른 매개변수 목록(오버로딩) 구현 가능.
- 효과: 재사용성, 유지보수성, 확장성, 설계 가독성 향상.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 3},
      {'date': '2021년 5월', 'question_id': 4},
      {'date': '2021년 5월', 'question_id': 5},
      {'date': '2021년 8월', 'question_id': 11},
      {'date': '2021년 8월', 'question_id': 5},
      {'date': '2021년 8월', 'question_id': 8},
      {'date': '2022년 3월', 'question_id': 20},
      {'date': '2022년 3월', 'question_id': 4},
      {'date': '2022년 4월', 'question_id': 11},
      {'date': '2022년 4월', 'question_id': 12},
      {'date': '2022년 4월', 'question_id': 26},
      {'date': '2022년 4월', 'question_id': 9},
    ],
  },
  "3. 디자인 패턴·SOLID 원칙·컴포넌트 재사용": {
    'description':
        '''- GoF 패턴 분류: 생성(Creational), 구조(Structural), 행위(Behavioral).
- 생성 패턴: 객체 생성 과정 추상화(Factory Method, Abstract Factory, Builder, Prototype, Singleton).
- 구조 패턴: 클래스/객체 조합으로 더 큰 구조(Adapter, Bridge, Composite, Decorator, Facade, Flyweight, Proxy).
- 행위 패턴: 객체 간 책임·알고리즘 캡슐화(Strategy, Observer, State 등).
- Builder는 ‘생성’ 패턴이며 구조 패턴이 아니다.
- 컴포넌트(Component): 명확한 인터페이스로만 접근 가능, 독립 배포·재사용 가능한 소프트웨어 단위.
- SOLID 중 OCP(개방-폐쇄 원칙): “확장에는 열려 있고, 변경에는 닫혀 있어야 한다.”''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 15},
      {'date': '2021년 3월', 'question_id': 4},
      {'date': '2021년 5월', 'question_id': 19},
      {'date': '2021년 5월', 'question_id': 6},
      {'date': '2021년 8월', 'question_id': 13},
      {'date': '2021년 8월', 'question_id': 6},
      {'date': '2022년 3월', 'question_id': 13},
      {'date': '2022년 3월', 'question_id': 14},
      {'date': '2022년 3월', 'question_id': 17},
      {'date': '2022년 4월', 'question_id': 14},
      {'date': '2022년 4월', 'question_id': 15},
    ],
  },
  "4. 애자일 개발 ‑ XP·스크럼과 4대 가치": {
    'description':
        '''- 애자일 선언 4대 가치: ① 개인 & 상호작용 ② 작동하는 SW ③ 고객 협력 ④ 변화 대응(문서·계획·계약보다 우선).
- XP(Extreme Programming): 짧은 반복, 지속적 리팩터링·테스트, 페어 프로그래밍, 고객 스토리 기반 개발.
- 스크럼: 제품 백로그–스프린트(1-4주)-데일리 스크럼-리뷰·회고. 스프린트는 장기간(3개월 이상)으로 잡지 않는다.
- 애자일 효과: 요구 변화 빠른 수용, 고객 만족, 위험 감소, 품질 향상.''',
    'related_questions': [
      {'date': '2021년 5월', 'question_id': 18},
      {'date': '2021년 8월', 'question_id': 14},
      {'date': '2021년 8월', 'question_id': 3},
      {'date': '2022년 3월', 'question_id': 10},
      {'date': '2022년 3월', 'question_id': 18},
      {'date': '2022년 3월', 'question_id': 2},
      {'date': '2022년 4월', 'question_id': 13},
      {'date': '2022년 4월', 'question_id': 3},
    ],
  },
  "5. 요구사항 개발·관리": {
    'description':
        '''- 단계: 도출(Elicitation) → 분석(Analysis) → 명세(Specification) → 검증/확인(Validation) → 관리(Change Control).
- 기능 요구: 시스템이 ‘무엇을’ 수행해야 하는지 정의.
- 비기능 요구: 성능, 보안, 사용성, 응답시간 등 ‘어떻게’ 수행할지에 대한 제약.
- 검증은 명세·설계가 타당한지 확인하되 모든 결함을 100% 찾을 수 없다.
- 어려움: 이해관계자 의사소통 차이, 요구 변동, 모호성·충돌 등.
- 관리도구 필요성: 변경 이력·추적성 확보, 영향도·비용/편익 분석, 요구 베이스라인 유지.''',
    'related_questions': [
      {'date': '2021년 5월', 'question_id': 17},
      {'date': '2021년 5월', 'question_id': 3},
      {'date': '2021년 5월', 'question_id': 7},
      {'date': '2021년 8월', 'question_id': 1},
      {'date': '2021년 8월', 'question_id': 7},
      {'date': '2022년 3월', 'question_id': 3},
      {'date': '2022년 4월', 'question_id': 18},
      {'date': '2022년 4월', 'question_id': 5},
    ],
  },
  "6. UI/UX 설계 지침과 인터페이스 유형": {
    'description':
        '''- 오류·경고 메시지는 이해하기 쉬운 언어·명확한 해결책·피해 범위 고지·시각·청각적 신호를 함께 제공한다(텍스트만 X).
- 피드백(Feedback): 사용자 입력에 즉시 시스템 상태·결과를 알려 주어 맥락 파악을 돕는다.
- UI 설계 가이드: 사용성 우선, 일관성, 오류 예방·복구, 심미성은 기능성을 해치지 않는 범위에서 고려.
- UI 유형: GUI, CLI, NUI(멀티터치·제스처 기반 자연 UI) 등.
- 설계 산출물: 스토리보드(화면 흐름), 목업(정적 시각 모형), 프로토타입(동적 시제품).
- 컨트롤 예: 라디오 버튼 – 다중 항목 중 1개 선택, 체크 박스 – 다중 선택 가능, 토글 – 두 상태 전환.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 28},
      {'date': '2021년 5월', 'question_id': 20},
      {'date': '2021년 5월', 'question_id': 28},
      {'date': '2021년 8월', 'question_id': 12},
      {'date': '2022년 3월', 'question_id': 16},
      {'date': '2022년 3월', 'question_id': 1},
      {'date': '2022년 3월', 'question_id': 9},
      {'date': '2022년 4월', 'question_id': 16},
      {'date': '2022년 4월', 'question_id': 17},
      {'date': '2022년 4월', 'question_id': 8},
    ],
  },
  "7. 미들웨어·인터페이스 통합 기술": {
    'description':
        '''- 미들웨어: 이질적 플랫폼·언어·프로토콜 간 통신을 추상화해 개발자가 세부 통신 방법을 알 필요 없도록 한다.
- MOM(Message-Oriented Middleware): 메시지 큐 기반 비동기·신뢰 전송, 즉답형 온라인 업무보다는 안정성 환경 적합.
- RPC(Remote Procedure Call) & Socket: 원격 프로시저 호출, 포트 바인딩 후 연결 수립 – 로컬 호출처럼 사용.
- JSON/XML/YAML: 속성-값 쌍 기반 개방형 데이터 포맷으로 시스템 간 인터페이스 데이터 교환에 활용.
- EAI(Message Bus, Hub-Spoke 등): 기업 내 애플리케이션 통합, 메시지 버스 방식은 미들웨어를 중심으로 연결.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 2},
      {'date': '2021년 3월', 'question_id': 5},
      {'date': '2021년 5월', 'question_id': 29},
      {'date': '2021년 8월', 'question_id': 19},
      {'date': '2022년 4월', 'question_id': 2},
      {'date': '2022년 4월', 'question_id': 38},
      {'date': '2022년 4월', 'question_id': 7},
    ],
  },
  "8. 소프트웨어 아키텍처 스타일": {
    'description':
        '''- MVC(Model-View-Controller): 모델은 도메인 데이터, 뷰는 표현, 컨트롤러는 입력 해석; 여러 뷰가 하나의 모델을 공유한다.
- Pipe-Filter: 데이터를 일 방향 파이프로 전달하며 각 필터가 독립 변환 수행(양방향 흐름 X), 프로세스 전환 오버헤드 존재.
- Master-Slave: 마스터가 제어·분배, 슬레이브가 연산·데이터 수집 수행 – 실시간·분산 시스템에서 활용.
- 데이터 중심(Repository), 레이어드, 클라이언트-서버, 메시지 버스 등 다양한 구조는 품질 속성(성능·확장성 등)에 따라 선택.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 12},
      {'date': '2021년 8월', 'question_id': 20},
      {'date': '2021년 8월', 'question_id': 9},
      {'date': '2022년 4월', 'question_id': 20},
    ],
  },
  "9. 소프트웨어 테스트 이론 및 기술": {
    'description':
        '''- 테스트 수준: 단위(Unit) → 통합(Integration) → 시스템(System) → 인수(Acceptance).
- 화이트박스: 내부 구조 기반 (경로, 조건, 루프 커버리지 등). 블랙박스: 명세 기반 (동치분할, 경계값 분석 등).
- Stub vs Driver: 하향식 통합 시 하위 모듈 Stub, 상향식 통합 시 상위 모듈 Driver를 가짜로 작성.
- 테스트 케이스 구성: 입력 데이터, 실행 조건, 예상 결과; 목표·전략 수립 이후 작성.
- 정적 검토: 워크스루(작성자 주도), 인스펙션(전문가·체크리스트 기반).
- 강도(Stress)·성능·보안·회복 등 특수 목적 테스트, 테스트 원칙(결함 집중, 살충제 패러독스 등) 숙지.
- 자동화 도구: xUnit류 단위 테스트, 성능(load) 테스트 툴, 정적 분석 툴 등.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 23},
      {'date': '2021년 3월', 'question_id': 39},
      {'date': '2021년 5월', 'question_id': 24},
      {'date': '2021년 5월', 'question_id': 25},
      {'date': '2021년 5월', 'question_id': 30},
      {'date': '2021년 8월', 'question_id': 21},
      {'date': '2021년 8월', 'question_id': 23},
      {'date': '2022년 3월', 'question_id': 22},
      {'date': '2022년 3월', 'question_id': 25},
      {'date': '2022년 3월', 'question_id': 30},
      {'date': '2022년 3월', 'question_id': 37},
      {'date': '2022년 4월', 'question_id': 21},
      {'date': '2022년 4월', 'question_id': 23},
      {'date': '2022년 4월', 'question_id': 25},
      {'date': '2022년 4월', 'question_id': 30},
      {'date': '2022년 4월', 'question_id': 35},
    ],
  },
  "10. 형상·버전 관리와 패키징": {
    'description':
        '''- 형상관리(SCM) 활동: 식별(Configuration Identification)-통제(Change Control)-상태 보고-감사(Audit).
- 형상 통제는 변경 요구를 등록 후 영향 분석·승인 절차를 거친다(즉시 수락 X).
- 버전 관리 방식: 중앙집중(RCS 등), 분산 Git 방식. 체크인(Check-In)은 저장소에 새 버전을 등록.
- 패키징: 실행 파일·라이브러리·설치 스크립트·매뉴얼을 사용자 중심으로 묶어 배포; 범용 OS·환경 고려.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 24},
      {'date': '2021년 3월', 'question_id': 36},
      {'date': '2021년 5월', 'question_id': 24},
      {'date': '2021년 5월', 'question_id': 27},
      {'date': '2021년 5월', 'question_id': 29},
      {'date': '2021년 5월', 'question_id': 32},
      {'date': '2022년 3월', 'question_id': 24},
      {'date': '2022년 3월', 'question_id': 27},
      {'date': '2022년 4월', 'question_id': 24},
      {'date': '2022년 4월', 'question_id': 29},
    ],
  },
  "11. 데이터 구조·알고리즘 기초": {
    'description':
        '''- 스택(Stack) LIFO, 연산 Push/Pop, 재귀·후위표기식 계산·DFS 구현에 활용.
- 큐(Queue) FIFO, 원형·데크·우선순위 큐 등 변형.
- 트리(Tree): 계층형 비선형 구조, 순회 Pre/In/Post-order, 편향 이진 탐색 트리는 최악 O(n).
- 검색: 선형 검색은 정렬 무관, 이진 검색은 정렬 필수·O(log n), 피보나치 검색은 비교 위치를 피보나치 수열로 결정.
- 정렬: 버블·선택·삽입(O(n²)), 퀵(평균 O(n log n), 피벗 사용), 병합·힙(O(n log n)).
- 해싱: 주소 계산법(제산, 제곱 등)과 충돌 해결(개방 주소, 체이닝 등)을 구분.''',
    'related_questions': [
      {'date': '2021년 3월', 'question_id': 22},
      {'date': '2021년 3월', 'question_id': 25},
      {'date': '2021년 3월', 'question_id': 31},
      {'date': '2021년 3월', 'question_id': 32},
      {'date': '2021년 3월', 'question_id': 33},
      {'date': '2021년 3월', 'question_id': 40},
      {'date': '2021년 5월', 'question_id': 30},
      {'date': '2021년 5월', 'question_id': 31},
      {'date': '2021년 5월', 'question_id': 32},
      {'date': '2021년 5월', 'question_id': 35},
      {'date': '2021년 5월', 'question_id': 40},
      {'date': '2021년 8월', 'question_id': 22},
      {'date': '2021년 8월', 'question_id': 23},
      {'date': '2021년 8월', 'question_id': 25},
      {'date': '2021년 8월', 'question_id': 37},
      {'date': '2022년 4월', 'question_id': 22},
      {'date': '2022년 4월', 'question_id': 31},
      {'date': '2022년 4월', 'question_id': 32},
      {'date': '2022년 4월', 'question_id': 37},
      {'date': '2022년 4월', 'question_id': 39},
    ],
  },
  "12. DRM(Digital Rights Management) 기술": {
    'description':
        '''- 목적: 디지털 콘텐츠의 무단 복제·배포 방지, 라이선스 기반 사용권 제어.
- 구성 요소: 패키저(콘텐츠 + 메타데이터 묶음), 콘텐츠 디스트리뷰터, 라이선스 서버/클리어링 하우스, DRM 에이전트.
- 핵심 기술: 암호화/키 관리, 인증, 정책 관리, 사용 추적, 클라이언트 제어(기기 제한 등). 방화벽은 DRM 구성요소가 아니다.''',
    'related_questions': [
      {'date': '2021년 5월', 'question_id': 28},
      {'date': '2021년 8월', 'question_id': 27},
      {'date': '2022년 4월', 'question_id': 27},
      {'date': '2022년 4월', 'question_id': 40},
    ],
  },
  "13. 위험 관리(Risk Management)": {
    'description':
        '''- Risk Identification → Analysis(확률·영향도 평가) → Response Planning(회피·완화·전가 등) → Monitoring & Control.
- 위험 모니터링: 발생 징후를 지속 관찰·기록하여 조기 경보를 가능하게 함.
- 위험 분석/관리 목적: 일정‧비용‧품질 손실 최소화, 프로젝트 성공 확률 극대화.''',
    'related_questions': [
      {'date': '2022년 3월', 'question_id': 40},
      {'date': '2022년 4월', 'question_id': 28},
    ],
  },
};

class SummaryLecture3Page extends StatefulWidget {
  final String dbPath;

  SummaryLecture3Page({required this.dbPath});

  @override
  _SummaryLecture3PageState createState() => _SummaryLecture3PageState();
}

class _SummaryLecture3PageState extends State<SummaryLecture3Page>
    with WidgetsBindingObserver {
  late DatabaseHelper dbHelper;
  bool isLoading = false;

  // 오디오 플레이어 관련 변수
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  bool _isAudioLoading = true;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  String _errorMessage = '';
  final List<double> _speedOptions = [0.8, 1.0, 1.2, 1.5, 2.0];
  double _currentSpeed = 1.0;
  bool _isAudioInitialized = false; // 오디오 초기화 상태 추가

  // 오디오 플레이어 리스너 구독을 관리하기 위한 변수 추가
  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _processingStateSubscription;

  // 테스트 모드 관련 변수 추가
  bool _isTestMode = false;
  Timer? _testModeTimer;
  static const Duration _testModeDuration = Duration(seconds: 10);

  // 광고 관련 변수 추가
  InterstitialAd? _interstitialAd;
  bool _isInterstitialAdLoaded = false;
  int _lastAdShowTime = 0;
  final int _adInterval = 240;
  bool _isAdShowing = false;
  bool _wasPlayingBeforeAd = false;
  int _adRetryCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // 테스트 모드 감지
    _isTestMode =
        const bool.fromEnvironment('DISABLE_ADS', defaultValue: false);
    print('SummaryLecture3Page: Test mode enabled: $_isTestMode');

    dbHelper = DatabaseHelper(widget.dbPath);

    // 오디오 초기화를 별도로 실행하여 UI 렌더링을 차단하지 않도록 함
    _initAudioPlayerAsync();

    // 광고 로드는 별도로 실행
    Future.microtask(() {
      if (mounted) {
        _loadInterstitialAd();
      }
    });
  }

  // 오디오 초기화를 비동기로 처리
  void _initAudioPlayerAsync() {
    // UI는 즉시 표시되도록 하고, 오디오 초기화는 백그라운드에서 처리
    Future.microtask(() async {
      if (mounted) {
        await _initAudioPlayer();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    // 테스트 모드 타이머 정리
    _cancelTestModeTimer();

    // 가장 먼저 오디오 플레이어 중지 및 구독 취소
    _audioPlayer.stop(); // 플레이를 즉시 멈춤
    _playerStateSubscription?.cancel();
    _playerStateSubscription = null;
    _durationSubscription?.cancel();
    _durationSubscription = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _processingStateSubscription?.cancel();
    _processingStateSubscription = null;

    _audioPlayer.dispose(); // 그 다음 플레이어 리소스 해제
    dbHelper.dispose();
    _interstitialAd?.dispose(); // 광고 리소스 해제
    super.dispose();
  }

  // 테스트 모드 타이머 시작
  void _startTestModeTimer() {
    if (!_isTestMode) return;

    _cancelTestModeTimer(); // 기존 타이머가 있다면 취소

    print(
        'SummaryLecture3Page: Starting test mode timer: ${_testModeDuration.inSeconds} seconds');
    _testModeTimer = Timer(_testModeDuration, () {
      print('SummaryLecture3Page: Test mode timer expired - stopping audio');
      if (mounted && _isPlaying) {
        _audioPlayer.pause();
      }
    });
  }

  // 테스트 모드 타이머 취소
  void _cancelTestModeTimer() {
    if (_testModeTimer != null) {
      print('SummaryLecture3Page: Cancelling test mode timer');
      _testModeTimer!.cancel();
      _testModeTimer = null;
    }
  }

  void _loadInterstitialAd() {
    if (!mounted) return; // 메서드 시작 시 mounted 확인

    print("DEBUG: 전면 광고 로드 시도 (시도 횟수: $_adRetryCount)");
    final adState = Provider.of<AdState>(context, listen: false);
    if (adState.adsRemoved || kDisableAdsForTesting) {
      print("DEBUG: 광고 제거됨 또는 테스트 모드임");
      return;
    }

    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          if (!mounted) {
            // 콜백 내에서도 mounted 확인
            ad.dispose(); // 로드되었지만 페이지가 사라졌으면 광고도 해제
            return;
          }
          print("DEBUG: 전면 광고 로드 성공");
          setState(() {
            _interstitialAd = ad;
            _isInterstitialAdLoaded = true;
            _adRetryCount = 0;
          });

          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              if (!mounted) return;
              print("DEBUG: 광고 닫힘");
              ad.dispose();
              setState(() {
                _isInterstitialAdLoaded = false;
                _isAdShowing = false;
              });

              if (_wasPlayingBeforeAd) {
                _audioPlayer.play();
              }

              if (!adState.adsRemoved && !kDisableAdsForTesting) {
                if (mounted) _loadInterstitialAd();
              }
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              if (!mounted) return;
              print("DEBUG: 광고 표시 실패: $error");
              ad.dispose();
              setState(() {
                _isInterstitialAdLoaded = false;
                _isAdShowing = false;
              });

              if (_wasPlayingBeforeAd) {
                _audioPlayer.play();
              }

              if (!adState.adsRemoved && !kDisableAdsForTesting) {
                if (mounted) _loadInterstitialAd();
              }
            },
            onAdShowedFullScreenContent: (ad) {
              print("DEBUG: 광고 전체화면으로 표시됨");
            },
          );
        },
        onAdFailedToLoad: (error) {
          if (!mounted) return;
          print('DEBUG: 전면 광고 로드 실패: $error');
          setState(() => _isInterstitialAdLoaded = false);

          _adRetryCount++;
          Future.delayed(Duration(seconds: 30), () {
            if (mounted) _loadInterstitialAd();
          });

          if (_isAdShowing && _wasPlayingBeforeAd) {
            if (mounted) {
              setState(() => _isAdShowing = false);
              _audioPlayer.play();
            }
          }
        },
      ),
    );
  }

  // _initAudioPlayer 메서드를 다음과 같이 완전히 교체하세요:

  Future<void> _initAudioPlayer() async {
    try {
      print('DEBUG: 오디오 플레이어 초기화 시작');

      if (!mounted) return;

      setState(() {
        _isAudioLoading = true;
        _errorMessage = '';
      });

      // 방법 1: AssetSource 직접 사용 (가장 권장되는 방법)
      try {
        print('DEBUG: AssetSource로 오디오 로딩 시도');

        // 경로에서 'assets/' 제거하고 시도
        await _audioPlayer.setAudioSource(
          AudioSource.asset('audio/summary/lecture3.mp3'),
          preload: true,
        );
        print('DEBUG: AssetSource 오디오 로딩 성공');
      } catch (assetError) {
        print('DEBUG: AssetSource 실패: $assetError');

        // 방법 2: 다른 경로로 시도
        try {
          print('DEBUG: 전체 경로로 AssetSource 시도');
          await _audioPlayer.setAudioSource(
            AudioSource.asset('assets/audio/summary/lecture3.mp3'),
            preload: true,
          );
          print('DEBUG: 전체 경로 AssetSource 성공');
        } catch (fullPathError) {
          print('DEBUG: 전체 경로도 실패: $fullPathError');

          // 방법 3: BytesAudioSource (마지막 수단)
          try {
            print('DEBUG: BytesAudioSource로 fallback 시도');
            final ByteData data =
                await rootBundle.load('assets/audio/summary/lecture3.mp3');
            print('DEBUG: 오디오 파일 로드 성공, 크기: ${data.lengthInBytes} bytes');

            if (!mounted) return;

            final Uint8List bytes = data.buffer.asUint8List();

            // BytesAudioSource 사용 시 preload 제거
            await _audioPlayer.setAudioSource(BytesAudioSource(bytes));
            print('DEBUG: BytesAudioSource 오디오 설정 완료');
          } catch (bytesError) {
            print('DEBUG: BytesAudioSource도 실패: $bytesError');

            // 방법 4: 임시 파일로 저장 후 로드
            try {
              print('DEBUG: 임시 파일 방식 시도');
              await _loadAudioFromTempFile();
              print('DEBUG: 임시 파일 방식 성공');
            } catch (tempError) {
              print('DEBUG: 모든 방법 실패: $tempError');
              throw Exception('모든 오디오 로딩 방법이 실패했습니다: $tempError');
            }
          }
        }
      }

      if (!mounted) return;

      // 성공적으로 로드된 경우에만 리스너 설정
      await _setupAudioListeners();
      await _audioPlayer.setSpeed(_currentSpeed);

      if (!mounted) return;

      setState(() {
        _isAudioLoading = false;
        _isAudioInitialized = true;
      });

      print('DEBUG: 오디오 플레이어 초기화 완료');
    } catch (e) {
      print("DEBUG: 오디오 초기화 전체 오류: $e");
      if (mounted) {
        setState(() {
          _isAudioLoading = false;
          _errorMessage = '오디오 초기화 오류: $e';
          _isAudioInitialized = false;
        });
      }
    }
  }

// 임시 파일을 사용한 오디오 로딩 메서드 추가
  Future<void> _loadAudioFromTempFile() async {
    final ByteData data =
        await rootBundle.load('assets/audio/summary/lecture3.mp3');
    final Uint8List bytes = data.buffer.asUint8List();

    // 임시 디렉토리에 파일 저장
    final Directory tempDir = await getTemporaryDirectory();
    final File tempFile = File('${tempDir.path}/temp_lecture3.mp3');
    await tempFile.writeAsBytes(bytes);

    // 임시 파일로부터 오디오 로드
    await _audioPlayer.setAudioSource(AudioSource.file(tempFile.path));

    print('DEBUG: 임시 파일에서 오디오 로드 완료: ${tempFile.path}');
  }

// 오디오 리스너 설정을 별도 메서드로 분리
  Future<void> _setupAudioListeners() async {
    // 기존 구독이 있다면 취소
    await _cancelAudioSubscriptions();

    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (!mounted) return;
      if (state.playing != _isPlaying) {
        setState(() {
          _isPlaying = state.playing;
        });
      }
    });

    _durationSubscription = _audioPlayer.durationStream.listen((d) {
      if (!mounted) return;
      if (d != null) {
        setState(() => _duration = d);
        print('DEBUG: 오디오 길이 설정: ${d.inMinutes}:${d.inSeconds % 60}');
      }
    });

    _positionSubscription = _audioPlayer.positionStream.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);

      int currentPositionInSeconds = p.inSeconds;
      if (_isPlaying &&
          _isInterstitialAdLoaded &&
          !_isAdShowing &&
          currentPositionInSeconds > 0 &&
          currentPositionInSeconds - _lastAdShowTime >= _adInterval) {
        print(
            "DEBUG: 광고 표시 조건 충족. 현재 시간: $currentPositionInSeconds, 마지막 광고 시간: $_lastAdShowTime");
        if (mounted) {
          setState(() {
            _isAdShowing = true;
            _wasPlayingBeforeAd = _isPlaying;
          });
        }
        _audioPlayer.pause();
        _lastAdShowTime = currentPositionInSeconds;
        if (mounted) _showInterstitialAd();
      }
    });

    _processingStateSubscription =
        _audioPlayer.processingStateStream.listen((state) {
      if (!mounted) return;
      if (state == ProcessingState.completed) {
        _cancelTestModeTimer();
        setState(() {
          _isPlaying = false;
          _position = _duration;
        });
      }
    });
  }

// 구독 취소 메서드
  Future<void> _cancelAudioSubscriptions() async {
    _playerStateSubscription?.cancel();
    _playerStateSubscription = null;
    _durationSubscription?.cancel();
    _durationSubscription = null;
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _processingStateSubscription?.cancel();
    _processingStateSubscription = null;
  }

  void _showInterstitialAd() {
    if (!mounted) return; // 메서드 시작 시 mounted 확인

    final adState = Provider.of<AdState>(context, listen: false);
    if (adState.adsRemoved || kDisableAdsForTesting) {
      print("DEBUG: 광고 표시 스킵 - 광고 제거됨 또는 테스트 모드");
      if (mounted) setState(() => _isAdShowing = false);
      if (_wasPlayingBeforeAd) {
        _audioPlayer.play();
      }
      return;
    }

    if (!_isInterstitialAdLoaded || _interstitialAd == null) {
      print("DEBUG: 광고 표시 실패 - 광고가 로드되지 않음");
      if (mounted) setState(() => _isAdShowing = false);
      if (_wasPlayingBeforeAd) {
        _audioPlayer.play();
      }
      if (mounted) _loadInterstitialAd();
      return;
    }

    print("DEBUG: 전면 광고 표시 시도");
    _interstitialAd!.show().catchError((error) {
      print("DEBUG: 광고 표시 중 오류 발생: $error");
      if (mounted) {
        setState(() => _isAdShowing = false);
        if (_wasPlayingBeforeAd) {
          _audioPlayer.play();
        }
        _loadInterstitialAd();
      }
    });
  }

  void _playPause() {
    if (!mounted || !_isAudioInitialized) return;

    if (_audioPlayer.playing) {
      // 일시정지 시 타이머 취소
      _cancelTestModeTimer();
      _audioPlayer.pause();
    } else {
      // 재생 시 테스트 모드에서 타이머 시작
      _audioPlayer.play();
      if (_isTestMode) {
        _startTestModeTimer();
      }
    }
  }

  void _changePlaybackSpeed(double speed) {
    if (!mounted || !_isAudioInitialized) return;
    setState(() {
      _currentSpeed = speed;
    });
    _audioPlayer.setSpeed(speed);
  }

// summary_lecture1.dart 파일

void _showQuestionDialog(BuildContext context, String date, int questionId) async {
  if (!mounted) return;

  // --- 제안해주신 로직 시작 ---

  // 1. 날짜 문자열 정규화 (예: '2022년 04월' -> '2022년 4월')
  // '04월'과 '4월'의 불일치 가능성을 처리합니다.
  final normalizedDate = date.replaceAll(' 0', ' ');

  // 2. 맵핑(constants.dart)을 통해 DB 파일 번호(examSession) 찾기
  int? examSession;
  // reverseRoundMapping은 constants.dart에 정의되어 있다고 가정합니다.
  // 이 파일이 import 되어 있는지 확인하세요. 예: import 'constants.dart';
  reverseRoundMapping.forEach((key, value) {
    if (value == normalizedDate) {
      examSession = key;
    }
  });

  // 맵핑되는 DB가 없으면 사용자에게 알림
  if (examSession == null) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('오류: "$date"에 해당하는 시험 회차 정보를 찾을 수 없습니다.')),
    );
    return;
  }

  try {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    // 3. 해당 DB 파일 경로 지정 (예: question1.db)
    String dbPath = 'assets/question$examSession.db';
    DatabaseHelper questionDb = DatabaseHelper.getInstance(dbPath);

    // 4. 새로 추가한 getQuestion 메서드 호출 (Question_id만 사용)
    final question = await questionDb.getQuestion(questionId);
    
    // --- 로직 종료 ---

    if (!mounted) {
      // questionDb.dispose(); // 개별 인스턴스 dispose는 필요시 사용
      return;
    }

    setState(() {
      isLoading = false;
    });

    if (question != null) {
      // 다이얼로그를 보여주는 코드는 기존과 동일하게 작동합니다.
      // ... (기존 다이얼로그 코드) ...
       final correctOption = question['Correct_Option'] != null
            ? int.tryParse(question['Correct_Option'].toString())
            : null;

      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? Colors.grey[800]
              : Colors.white,
          title: Row(
            children: [
              Icon(Icons.play_circle_fill, color: Colors.blue),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  '$date - Question $questionId',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : Colors.black,
                    fontSize: 18,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (question['Big_Question'] != null &&
                    question['Big_Question'].toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: _buildContent(
                      question['Big_Question'],
                      context,
                      isBold: true,
                    ),
                  ),
                if (question['Question'] != null &&
                    question['Question'].toString().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildContent(
                      question['Question'],
                      context,
                    ),
                  ),
                if (question['Image'] != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: _buildContent(
                      question['Image'],
                      context,
                      isImage: true,
                    ),
                  ),
                ...List.generate(4, (index) {
                  final optionKey = 'Option${index + 1}';
                  final optionData = question[optionKey];
                  if (optionData == null ||
                      (optionData is String && optionData.isEmpty)) {
                    return SizedBox.shrink();
                  }
                  final isCorrect = correctOption == index + 1;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${['➀', '➁', '➂', '➃'][index]} ',
                          style: TextStyle(
                            fontSize: 16,
                            color: isCorrect
                                ? Colors.blue
                                : (Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? Colors.white
                                    : Colors.black),
                            fontWeight: isCorrect
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        Expanded(
                          child: _buildContent(
                            optionData,
                            context,
                            isCorrect: isCorrect,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                Divider(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey[600]
                      : Colors.grey[300],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12.0),
                  child: Text(
                    '정답 설명',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.blue
                          : Colors.blue[700],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    question['Answer_description']?.toString() ?? '설명 없음',
                    style: TextStyle(
                      fontSize: 15,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                '닫기',
                style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white70
                        : Colors.grey[600]),
              ),
            ),
          ],
        ),
      );
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('question$examSession.db에서 Question_id $questionId에 해당하는 문제를 찾을 수 없습니다.'),
          backgroundColor: Colors.red,
        ),
      );
    }
    // 데이터베이스 인스턴스는 앱 전체에서 관리되므로 여기서 개별적으로 닫지 않는 것이 좋습니다.
    // DatabaseHelper.disposeInstance(dbPath); 
  } catch (e) {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('문제 데이터를 로드하는 중 오류가 발생했습니다: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

  Widget _buildContent(dynamic data, BuildContext context,
      {bool isBold = false, bool isCorrect = false, bool isImage = false}) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    Uint8List? imageBytes;

    try {
      if (data is Uint8List) {
        imageBytes = data;
      } else if (data is List<dynamic>) {
        try {
          imageBytes = Uint8List.fromList(data.cast<int>());
        } catch (e) {
          // 변환 실패 시 아무것도 하지 않음
        }
      }
    } catch (e) {
      // 데이터 변환 중 오류 발생 시 아무것도 하지 않음
    }

    if (imageBytes != null && imageBytes.length > 100) {
      bool isValidImage = false;
      if (imageBytes.length > 4) {
        if (imageBytes[0] == 0xFF &&
            imageBytes[1] == 0xD8 &&
            imageBytes[2] == 0xFF) {
          // JPEG
          isValidImage = true;
        } else if (imageBytes[0] == 0x89 &&
            imageBytes[1] == 0x50 &&
            imageBytes[2] == 0x4E &&
            imageBytes[3] == 0x47) {
          // PNG
          isValidImage = true;
        } else if (imageBytes[0] == 0x47 &&
            imageBytes[1] == 0x49 &&
            imageBytes[2] == 0x46) {
          // GIF
          isValidImage = true;
        }
      }

      if (isValidImage) {
        return Container(
          constraints: BoxConstraints(maxWidth: 280, maxHeight: 400),
          child: Image.memory(
            imageBytes,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Text('이미지를 표시할 수 없습니다.',
                  style: TextStyle(color: Colors.red, fontSize: 14));
            },
          ),
        );
      } else {
        return Text('[이미지 데이터 - 표시할 수 없음]',
            style: TextStyle(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: isDarkMode ? Colors.grey : Colors.grey[700]));
      }
    } else {
      String text = data?.toString() ?? '';
      if (text.length > 100 && RegExp(r'^\d+$').hasMatch(text)) {
        return Text('[이미지 데이터로 추정됨]',
            style: TextStyle(
                fontSize: 15,
                fontStyle: FontStyle.italic,
                color: isDarkMode ? Colors.grey : Colors.grey[700]));
      }
      return Text(
        text,
        style: TextStyle(
          fontSize: 16,
          color: isCorrect
              ? Colors.blue
              : (isDarkMode ? Colors.white : Colors.black),
          fontWeight: isBold
              ? FontWeight.bold
              : (isCorrect ? FontWeight.bold : FontWeight.normal),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          '비법노트',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: isDarkMode ? Color(0xFF3A4A68) : Color(0xFF4A90E2),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.home, color: Colors.white),
            onPressed: () {
              if (!mounted) return; // 네비게이션 전 mounted 확인
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => HomePage()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      backgroundColor: isDarkMode ? Color(0xFF1C1C28) : Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // 테스트 모드 표시 배너 추가
            if (_isTestMode)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8.0),
                color: Colors.orange.withOpacity(0.8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.info, color: Colors.white, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '테스트 모드: 10초 자동 정지',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            // 오디오 플레이어 UI - 항상 표시
            Container(
              color: isDarkMode ? Color(0xFF252535) : Colors.grey[100],
              padding: EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // 타이틀
                  Text(
                    "강의 듣기",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 12),

                  // 오디오 상태에 따른 UI 표시
                  if (_isAudioLoading)
                    // 로딩 중
                    Column(
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isDarkMode ? Colors.blue[300]! : Colors.blue,
                          ),
                        ),
                        SizedBox(height: 12),
                        Text(
                          '오디오를 준비하고 있습니다...',
                          style: TextStyle(
                            fontSize: 14,
                            color:
                                isDarkMode ? Colors.white70 : Colors.grey[600],
                          ),
                        ),
                      ],
                    )
                  else if (_errorMessage.isNotEmpty)
                    // 오류 발생
                    Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        SizedBox(height: 12),
                        Text(
                          _errorMessage,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _errorMessage = '';
                              _isAudioLoading = true;
                            });
                            _initAudioPlayer();
                          },
                          child: Text('다시 시도'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    )
                  else
                    // 정상 오디오 플레이어 UI
                    Column(
                      children: [
                        // 재생/일시정지 버튼
                        ElevatedButton(
                          onPressed: _isAudioInitialized ? _playPause : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isDarkMode
                                ? Colors.blueGrey[700]
                                : Color(0xFF4A90E2),
                            minimumSize: Size(double.infinity, 45),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                _isPlaying ? '일시정지' : '강의 재생',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),

                        // 컨트롤
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${_position.inMinutes}:${(_position.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[800],
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '재생 속도: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.grey[800],
                                  ),
                                ),
                                DropdownButton<double>(
                                  value: _currentSpeed,
                                  isDense: true,
                                  underline: Container(),
                                  icon: Icon(
                                    Icons.arrow_drop_down,
                                    color: isDarkMode
                                        ? Colors.white70
                                        : Colors.grey[800],
                                  ),
                                  dropdownColor: isDarkMode
                                      ? Colors.grey[800]
                                      : Colors.white,
                                  onChanged: _isAudioInitialized
                                      ? (double? newValue) {
                                          if (newValue != null) {
                                            _changePlaybackSpeed(newValue);
                                          }
                                        }
                                      : null,
                                  items: _speedOptions
                                      .map<DropdownMenuItem<double>>(
                                          (double value) {
                                    return DropdownMenuItem<double>(
                                      value: value,
                                      child: Text(
                                        '${value}x',
                                        style: TextStyle(
                                          color: isDarkMode
                                              ? Colors.white
                                              : Colors.black,
                                          fontSize: 14,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                            Text(
                              '${_duration.inMinutes}:${(_duration.inSeconds % 60).toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDarkMode
                                    ? Colors.white70
                                    : Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8),

                        // 슬라이더
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor:
                                isDarkMode ? Colors.blue[300] : Colors.blue,
                            inactiveTrackColor: isDarkMode
                                ? Colors.grey[700]
                                : Colors.grey[300],
                            thumbColor:
                                isDarkMode ? Colors.blue[300] : Colors.blue,
                            overlayColor: isDarkMode
                                ? Colors.blue.withAlpha(32)
                                : Colors.blue.withAlpha(32),
                            thumbShape:
                                RoundSliderThumbShape(enabledThumbRadius: 8),
                            overlayShape:
                                RoundSliderOverlayShape(overlayRadius: 16),
                          ),
                          child: Slider(
                            value: _position.inSeconds.toDouble(),
                            max: _duration.inSeconds.toDouble() > 0
                                ? _duration.inSeconds.toDouble()
                                : 1.0,
                            onChanged: _isAudioInitialized
                                ? (value) async {
                                    if (!mounted) return; // seek 전 mounted 확인
                                    await _audioPlayer
                                        .seek(Duration(seconds: value.toInt()));
                                  }
                                : null,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),

            // 노트 내용
            Expanded(
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: studyNotes.entries.map((mainTopicEntry) {
                        final mainTopic = mainTopicEntry.key;
                        final mainValue = mainTopicEntry.value;
                        final mainDesc = mainValue['description'] as String;
                        List<Map<String, dynamic>> relatedQuestions = [];
                        if (mainValue.containsKey('related_questions') &&
                            mainValue['related_questions'] != null) {
                          final rawQuestions =
                              mainValue['related_questions'] as List<dynamic>;
                          if (rawQuestions.isNotEmpty) {
                            relatedQuestions = rawQuestions
                                .map((q) => q as Map<String, dynamic>)
                                .toList();
                          }
                        }
                        return Card(
                          margin: EdgeInsets.only(bottom: 24),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          color: isDarkMode ? Color(0xFF2A2A3C) : Colors.white,
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: _getTopicColor(mainTopic),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          mainTopic.split('.').first,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        mainTopic.split('. ').last,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: isDarkMode
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                    height: 24,
                                    color: isDarkMode
                                        ? Colors.grey[700]
                                        : Colors.grey[300]),
                                Padding(
                                  padding: EdgeInsets.only(bottom: 16),
                                  child: Text(
                                    mainDesc,
                                    style: TextStyle(
                                      fontSize: 15,
                                      color: isDarkMode
                                          ? Colors.white70
                                          : Colors.grey[800],
                                    ),
                                  ),
                                ),
                                if (relatedQuestions.isNotEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: isDarkMode
                                          ? Color(0xFF22222E)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.play_circle_fill,
                                              size: 16,
                                              color: isDarkMode
                                                  ? Colors.blue[300]
                                                  : Colors.blue[700],
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              '관련 문제',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                                color: isDarkMode
                                                    ? Colors.blue[300]
                                                    : Colors.blue[700],
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 8),
                                        Wrap(
                                          spacing: 8.0,
                                          runSpacing: 8.0,
                                          children:
                                              relatedQuestions.map((question) {
                                            final date = question['date'];
                                            final questionId =
                                                question['question_id'];
                                            final shortDate = date
                                                .toString()
                                                .replaceAll('년 ', '.')
                                                .replaceAll('월', '');
                                            return InkWell(
                                              onTap: () => _showQuestionDialog(
                                                  context, date, questionId),
                                              child: Container(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6),
                                                decoration: BoxDecoration(
                                                  color: isDarkMode
                                                      ? Colors.blueGrey[800]
                                                      : Colors.blue[50],
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  '$shortDate (#$questionId)',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: isDarkMode
                                                        ? Colors.blue[200]
                                                        : Colors.blue[700],
                                                  ),
                                                ),
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  if (isLoading)
                    Container(
                      color: Colors.black.withOpacity(0.3),
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTopicColor(String topic) {
    int topicNumber = int.tryParse(topic.split('.').first) ?? 0;
    switch (topicNumber) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.purple;
      case 4:
        return Colors.orange;
      case 5:
        return Colors.pink;
      case 6:
        return Colors.teal;
      default:
        return Colors.blue;
    }
  }
}

class BytesAudioSource extends StreamAudioSource {
  final Uint8List _buffer;

  BytesAudioSource(this._buffer);

  @override
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    start = start ?? 0;
    end = end ?? _buffer.length;
    return StreamAudioResponse(
      sourceLength: _buffer.length,
      contentLength: end - start,
      offset: start,
      stream: Stream.value(_buffer.sublist(start, end)),
      contentType: 'audio/mpeg',
    );
  }
}
