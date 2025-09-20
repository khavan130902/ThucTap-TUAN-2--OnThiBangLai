// lib/services/db_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'onthi.db'); // Sửa lỗi ở đây!

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  // Phương thức này sẽ lấy TẤT CẢ các câu hỏi từ bảng 'questions'
  Future<List<Map<String, dynamic>>> getAllQuestions() async {
    final db = await database;
    return await db.query('questions'); // Lấy tất cả các cột từ bảng 'questions'
  }

  Future _onCreate(Database db, int version) async {
    // Bảng Topics
    await db.execute('''
      CREATE TABLE topics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title VARCHAR(128),
        description TEXT,
        featureimg TEXT,
        parent INTEGER,
        pos INTEGER,
        status VARCHAR(16)
      )
    ''');

    // Bảng Questions
    await db.execute('''
      CREATE TABLE questions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title VARCHAR(64),
        content VARCHAR(512),
        image TEXT,
        audio VARCHAR(128),
        ansa VARCHAR(512),
        ansb VARCHAR(512),
        ansc VARCHAR(512),
        ansd VARCHAR(512),
        ansright VARCHAR(1),
        anshint TEXT,
        topic_id INTEGER,
        mandatory INTEGER DEFAULT 0,
        pos INTEGER,
        status VARCHAR(16),
        FOREIGN KEY(topic_id) REFERENCES topics(id)
      )
    ''');

    // Bảng Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');

    // Bảng Results
    await db.execute('''
      CREATE TABLE results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        score INTEGER,
        total INTEGER,
        passed INTEGER,
        failed_due_mandatory INTEGER,
        taken_at TEXT
      )
    ''');
    await db.execute('''
        CREATE TABLE exam_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT,
          score INTEGER,
          total_questions INTEGER,
          passed INTEGER
        );
      ''');

    // Nếu muốn lưu từng câu trả lời của mỗi lần thi
    await db.execute('''
        CREATE TABLE exam_answers (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          history_id INTEGER,
          question_id INTEGER,
          answer TEXT,
          FOREIGN KEY (history_id) REFERENCES exam_history(id)
        );
      ''');
    // ---------------- Demo data ----------------

    // Demo Topics
    await db.insert('topics', {
      'id': 1,
      'title': 'Chương 1 - Quy định chung và quy tắc giao thông đường bộ',
      'description': 'Các quy định pháp luật về an toàn giao thông đường bộ',
      'pos': 1,
      'status': 'active'
    });
    await db.insert('topics', {
      'id': 2,
      'title': 'Chương 2 - Văn hóa giao thông, đạo đức người lái xe, kỹ năng phòng cháy, chữa cháy và cứu hộ cứu nạn',
      'description': 'Văn hóa giao thông',
      'pos': 2,
      'status': 'active'
    });

    await db.insert('topics', {
      'id': 3,
      'title': 'Chương 3 - Kỹ thuật lái xe',
      'description': 'Kỹ thuật lái xe',
      'pos': 3,
      'status': 'active'
    });

    await db.insert('topics', {
      'id': 4,
      'title': 'Chương 4 - Cấu tạo và sửa chữa',
      'description': 'Cấu tạo và sửa chữa',
      'pos': 4,
      'status': 'active'
    });

    await db.insert('topics', {
      'id': 5,
      'title': 'Chương 5 - Báo hiệu đường bộ ',
      'description': 'Báo hiệu đường bộ',
      'pos': 5,
      'status': 'active'
    });

    // Demo Questions
    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 1 - 89',
      'content': 'Khi đang lái xe xuống dốc gặp một xe đang đi lên dốc, người lái xe phải làm gì?',
      'ansa': 'Tiếp tục đi và phát tín hiệu cho xe lên dốc nhường đường cho xe bạn.',
      'ansb': 'Nhường đường cho xe lên dốc.',
      'ansc': 'Chỉ nhường đường khi xe lên dốc nháy đèn.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 2 - 90',
      'content': 'Người lái xe phải làm gì để bảo đảm an toàn khi lái xe trên đường cong có tầm nhìn bị hạn chế?',
      'ansa': 'Quan sát, giảm tốc độ hoặc dừng lại để bảo đảm an toàn.',
      'ansb': 'Đi sang làn đường của xe ngược chiều để mở rộng tầm nhìn và vượt xe khác.',
      'ansc': 'Cho xe đi sát bên phải làn đường, bật tín hiệu báo hiệu để vượt bên phải xe khác.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 3 - 91',
      'content': 'Tại nơi đường giao nhau, người lái xe đang đi trên đường không ưu tiên, đường nhánh phải nhường đường như thế nào là đúng quy tắc giao thông?',
      'ansa': 'Nhường đường cho xe đi ở bên phải mình tới.',
      'ansb': 'Nhường đường cho xe đi ở bên trái mình tới.',
      'ansc': 'Nhường đường cho xe đi trên đường ưu tiên hoặc đường chính từ bất kỳ hướngnào tới.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 4 - 92',
      'content': 'Tại nơi đường giao nhau có báo hiệu đi theo vòng xuyến, người lái xe phải nhường đường như thế nào là đúng quy tắc giao thông?',
      'ansa': 'Nhường đường cho xe đi đến từ bên phải.',
      'ansb': 'Nhường đường cho xe đi đến từ bên trái.',
      'ansc': 'Không phải nhường đường.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 5 - 93',
      'content': 'Tại nơi đường giao nhau không có báo hiệu đi theo vòng xuyến, người điều khiển phương tiện phải nhường đường như thế nào là đúng quy tắc giao thông?',
      'ansa': 'Phải nhường đường cho xe đi đến từ bên phải.',
      'ansb': 'Xe báo hiệu xin đường trước, xe đó được đi trước.',
      'ansc': 'Phải nhường đường cho xe đi đến từ bên trái.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 6 - 94',
      'content': 'Người lái xe phải nhanh chóng giảm tốc độ, đi sát lề đường bên phải hoặc dừng lại để nhường đường cho các loại xe nào dưới đây?',
      'ansa': 'Xe chữa cháy của Cảnh sát phòng cháy, chữa cháy và cứu nạn, cứu hộ và xe chữa cháy của các lực lượng khác; xe của lực lượng quân sự, công an và kiểm sát; đoàn xe có xe Cảnh sát giao thông dẫn đường; xe cứu thương; xe hộ đê không có tín hiệu ưu tiên theo quy định.',
      'ansb': 'Xe ưu tiên gồm xe chữa cháy của Cảnh sát phòng cháy, chữa cháy và cứu nạn,cứu hộ và xe chữa cháy của các lực lượng khác được huy động đi làm nhiệm vụ chữa cháy; xe của lực lượng quân sự, công an và kiểm sát đi làm nhiệm vụ khẩn cấp; đoàn xe có xe Cảnh sát giao thông dẫn đường; xe cứu thương đi làm nhiệm vụ cấp cứu; xe hộ đê đi làm nhiệm vụ; xe đi làm nhiệm vụ cứu nạn, cứu hộ, khắc phục sự cố thiên tai, dịch bệnh hoặc xe đi làm nhiệm vụ trong tình trạng khẩn cấp theo quy định của pháp luật; đoàn xe tang.',
      'ansc': 'Xe ô tô, xe máy, đoàn xe đang diễu hành có tổ chức có báo tín hiệu xin vượt bằng còi và đèn.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 7 - 95',
      'content': 'Xe ưu tiên (trừ đoàn xe tang) tham gia giao thông đường bộ khi đi làm nhiệm vụ được quyền ưu tiên nào dưới đây?',
      'ansa': 'Không bị hạn chế tốc độ.',
      'ansb': 'Được phép đi không phụ thuộc vào tín hiệu đèn giao thông, đi vào đường ngược chiều, các đường khác có thể đi được.',
      'ansc': 'Được đi ngược chiều trên làn dừng xe khẩn cấp trên đường cao tốc.',
      'ansd': 'Cả ba ý trên.',
      'ansright': 'D',
      'mandatory': 1,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 8 - 96',
      'content': 'Khi có tín hiệu của xe ưu tiên, người và phương tiện tham gia giao thông đường bộ phải tuân thủ quy định nào dưới đây?',
      'ansa': 'Giảm tốc độ, đi sát lề đường bên phải hoặc dừng lại để nhường đường.',
      'ansb': 'Tăng tốc độ và đi sát lề đường bên phải để nhường đường.',
      'ansc': 'Giảm tốc độ, đi sát lề đường bên trái để nhường đường.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 9 - 97',
      'content': 'Khi đang lái xe, phía trước có một xe Cảnh sát giao thông không phát tín hiệu ưu tiên, người lái xe có được phép vượt hay không?',
      'ansa': 'Không được vượt.',
      'ansb': 'Được phép vượt ở phần đường dành cho người đi bộ qua đường.',
      'ansc': 'Được vượt khi bảo đảm an toàn.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 10 - 98',
      'content': 'Khi đang lái xe, phía trước có một xe cứu thương đang phát tín hiệu ưu tiên, người lái xe có được phép vượt hay không?',
      'ansa': 'Không được vượt.',
      'ansb': 'Được vượt khi đang đi trên cầu.',
      'ansc': 'Được phép vượt khi đi qua nơi giao nhau có ít phương tiện cùng tham gia giao thông.',
      'ansd': 'Được vượt khi bảo đảm an toàn.',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 11 - 99',
      'content': 'Khi tới đường ngang không có người gác, chắn đường bộ, chuông, đèn tín hiệu, người tham gia giao thông đường bộ phải làm gì để bảo đảm an toàn?',
      'ansa': 'Dừng lại về bên phải đường của mình, trước vạch dừng xe và quan sát hai phía, khi không có phương tiện giao thông đường sắt tới mới được đi qua.',
      'ansb': 'Quan sát hai phía, khi không có phương tiện giao thông đường sắt tới thì nhanh chóng đi qua.',
      'ansc': 'Dừng lại khoảng cách tối thiểu 3 mét tính từ ray đường sắt gần nhất, khi không có phương tiện giao thông đường sắt tới thì nhanh chóng đi qua.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 12 - 100',
      'content': 'Tại đường ngang, cầu chung đường sắt, khi có hiệu lệnh của nhân viên gác chắn, đèn đỏ sáng nhấp nháy, chuông kêu, chắn đường bộ đang dịch chuyển hoặc đã đóng, người tham gia giao thông đường bộ phải làm gì để bảo đảm an toàn?',
      'ansa': 'Dừng lại về bên trái đường của mình, trước vạch dừng xe.',
      'ansb': 'Dừng lại giữa đường của mình, trước vạch dừng xe',
      'ansc': 'Dừng lại về bên phải đường của mình, trước vạch dừng xe.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 13 - 101',
      'content': 'Khi xe ô tô bị hư hỏng, bị tai nạn trên đường ngang, cầu chung đường sắt mà không thể di chuyển ngay khỏi phạm vi an toàn đường sắt, người lái xe và người có mặt xử lý như thế nào là đúng quy định?',
      'ansa': 'Người lái xe và người có mặt phải ngay lập tức báo hiệu để dừng tàu, thực hiện các biện pháp bảo đảm an toàn.',
      'ansb': 'Để xe lại, tìm cách báo cho người quản lý đường sắt, nhà ga nơi gần nhất.',
      'ansc': 'Không di chuyển phương tiện, tự khắc phục sửa chữa.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 14 - 102',
      'content': 'Người tham gia giao thông đường bộ phải dừng lại về bên phải đường của mình trước vạch dừng xe tại đường ngang, cầu chung đường sắt khi có báo hiệu nào dưới đây?',
      'ansa': 'Hiệu lệnh của nhân viên gác chắn.',
      'ansb': 'Đèn đỏ sáng nhấp nháy, chuông kêu.',
      'ansc': 'Chắn đường bộ đang dịch chuyển hoặc đã đóng.',
      'ansd': 'Cả ba ý trên.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 15 - 103',
      'content': 'Người điều khiển phương tiện tham gia giao thông trong hầm đường bộ ngoài việc phải tuân thủ các quy tắc giao thông còn phải thực hiện những quy định nào dưới đây?',
      'ansa': 'Xe cơ giới, xe máy chuyên dùng phải bật đèn chiếu gần; xe thô sơ phải bật đèn hoặc có vật phát sáng báo hiệu; không dừng xe, đỗ xe trong hầm đường bộ; trường hợp gặp sự cố kỹ thuật hoặc bất khả kháng khác buộc phải dừng xe, đỗ xe, người lái xe, người điều khiển xe máy chuyên dùng phải đưa xe vào vị trí dừng xe, đỗ xe khẩn cấp, nếu không di chuyển được, phải có báo hiệu bằng đèn khẩn cấp và đặt biển hoặc đèn cảnh báo về phía sau xe khoảng cách bảo đảm an toàn.',
      'ansb': 'Xe cơ giới, xe máy chuyên dùng phải bật đèn chiếu xa; được dừng xe, đỗ xe khi cần thiết.',
      'ansc': 'Phải cho xe chạy trên một làn đường và chỉ chuyển làn ở nơi được phép; được quay đầu xe, lùi xe khi cần thiết.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 16 - 104',
      'content': 'Việc nối giữa xe kéo với xe được kéo trong trường hợp hệ thống hãm của xe được kéo không còn hiệu lực thì xe kéo nhau phải nối bằng cách nào?',
      'ansa': 'Nối bằng dây cáp có độ dài 6 mét.',
      'ansb': 'Nối bằng dây cáp có độ dài 8 mét.',
      'ansc': 'Nối bằng thanh nối cứng.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 17 - 105',
      'content': 'Xe kéo rơ moóc, xe ô tô đầu kéo khi tham gia giao thông đường bộ phải tuân thủ quy tắc giao thông nào ghi ở dưới đây?',
      'ansa': 'Chỉ được kéo rơ moóc, sơ mi rơ moóc phù hợp với thiết kế của xe; việc kết nối xe kéo với rơ moóc, xe ô tô đầu kéo với sơ mi rơ moóc phải bảo đảm chắc chắn, an toàn.',
      'ansb': 'Phải có tổng trọng lượng tương đương tổng trọng lượng của rơ moóc hoặc phải có hệ thống hãm có hiệu lực cho rơ moóc.',
      'ansc': 'Phải được lắp phanh phụ theo quy định để đảm bảo an toàn.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 18 - 106',
      'content': 'Luật Trật tự, an toàn giao thông đường bộ quy định về xe kéo xe, xe kéo rơ moóc và xe ô tô đầu kéo kéo sơ mi rơ moóc như thế nào dưới đây?',
      'ansa': 'Một xe ô tô được kéo theo nhiều xe ô tô hoặc xe máy chuyên dùng khác khi xe được kéo không tự chạy được (trừ trường hợp xe vận chuyển hàng siêu trường, siêu trọng).',
      'ansb': 'Xe được kéo phải có người điều khiển và hệ thống lái của xe đó phải còn hiệu lực; việc nối xe kéo với xe được kéo phải bảo đảm chắc chắn, an toàn; trường hợp hệ thống hãm của xe được kéo không còn hiệu lực thì xe kéo nhau phải nối bằng thanh nối cứng. Phía trước của xe kéo và phía sau của xe được kéo phải có biển báo hiệu, có đèn cảnh báo nhấp nháy màu vàng.',
      'ansc': 'Cả hai ý trên.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 19 - 107',
      'content': 'Người điều khiển phương tiện tham gia giao thông đường bộ phải quan sát, giảm tốc độ hoặc dừng lại để bảo đảm an toàn trong các trường hợp nào dưới đây?',
      'ansa': 'Có báo hiệu cảnh báo nguy hiểm hoặc có chướng ngại vật trên đường; chuyển hướng xe chạy hoặc tầm nhìn bị hạn chế.',
      'ansb': 'Nơi cầu, cống hẹp, đập tràn, đường ngầm, hầm chui, hầm đường bộ; có vật nuôi đi trên đường hoặc chăn thả ở ven đường.',
      'ansc': 'Điểm dừng xe, đỗ xe trên đường bộ có khách đang lên, xuống xe.',
      'ansd': 'Cả ba ý trên.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 20 - 108',
      'content': 'Trên đường mà mỗi chiều đường xe chạy chỉ có một làn đường dành cho xe cơ giới, người lái xe không được vượt xe khác trong trường hợp nào dưới đây?',
      'ansa': 'Có chướng ngại vật phía trước, xe chạy phía trước có tín hiệu vượt xe khác.',
      'ansb': 'Xe chạy phía trước đã có tín hiệu rẽ phải và tránh về bên phải.',
      'ansc': 'Cả hai ý trên.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 21 - 109',
      'content': ' Người lái xe được phép vượt xe khác về bên phải trong trường hợp nào dưới đây?',
      'ansa': 'Xe phía trước có tín hiệu rẽ trái hoặc đang rẽ trái hoặc khi xe chuyên dùng đang làm việc trên đường mà không thể vượt bên trái.',
      'ansb': 'Xe phía trước đang đi sát lề đường bên trái.',
      'ansc': 'Cả hai ý trên.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 1,
      'title': 'Câu hỏi 22 - 110',
      'content': 'Khi có xe xin vượt, người lái xe mô tô xử lý như thế nào nếu đủ điều kiện an toàn cho xe phía sau vượt?',
      'ansa': 'Giảm tốc độ, có tín hiệu rẽ phải để báo hiệu cho người điều khiển phương tiện tham gia giao thông đường bộ phía sau biết được vượt và đi sát về bên phải của phần đường xe chạy cho đến khi xe sau đã vượt qua, không được cản trở đối với xe xin vượt.',
      'ansb': 'Lái xe vào lề đường bên trái và giảm tốc độ để xe phía sau vượt qua, không được gây trở ngại đối với xe xin vượt.',
      'ansc': 'CTăng tốc độ, đi sát về bên phải của phần đường xe chạy cho đến khi xe sau đã vượt qua.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 1,
      'status': 'active',
    });




    await db.insert('questions', {
      'topic_id': 2,
      'title': 'Câu hỏi 16 - 193',
      'content': 'Khi tham gia giao thông việc sử dụng còi xe nên dùng như thế nào để thể hiện là người có văn hóa giao thông?',
      'ansa': 'Chỉ bấm còi khi thật sự cần thiết, không bấm còi liên tục hoặc kéo dài, sử dụng còi với mức âm lượng theo quy định.',
      'ansb': 'Bấm còi liên tục để các xe khác nhường đường.',
      'ansc': 'Bấm còi to khi đi qua khu vực đông dân cư.',
      'ansd': 'Không cần dùng còi, tránh gây tiếng ồn là văn minh.',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 2,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 2,
      'title': 'Câu hỏi 17 - 194',
      'content': 'Người điều khiển phương tiện tham giao thông đường bộ gây ra tai nạn giao thông đường bộ, người liên quan đến vụ tai nạn giao thông đường bộ có trách nhiệm gì dưới đây?',
      'ansa': 'Dừng ngay phương tiện, cảnh báo nguy hiểm, giữ nguyên hiện trường, trợ giúp người bị nạn và báo tin cho cơ quan Công an, cơ sở khám bệnh, chữa bệnh.',
      'ansb': 'Ở lại hiện trường vụ tai nạn giao thông đường bộ cho đến khi người của cơ quan Công an đến, trừ trường hợp phải đi cấp cứu, đưa người bị nạn đi cấp cứu hoặc xét thấy bị đe dọa đến tính mạng, sức khỏe nhưng phải đến trình báo ngay cơ quan Công an, Ủy ban nhân dân nơi gần nhất.',
      'ansc': 'Cung cấp thông tin xác định danh tính về bản thân, người liên quan đến vụ tai nạn giao thông đường bộ và thông tin liên quan của vụ tai nạn giao thông đường bộ cho cơ quan có thẩm quyền.',
      'ansd': 'Cả ba ý trên.',
      'ansright': 'D',
      'mandatory': 1,
      'pos': 2,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 2,
      'title': 'Câu hỏi 18 - 195',
      'content': 'Người có mặt tại nơi xảy ra vụ tai giao thông đường bộ có trách nhiệm gì dưới đây?',
      'ansa': 'Giúp đỡ, cứu chữa kịp thời người bị nạn; báo tin ngay cho cơ quan Công an, cơ sở khám bệnh, chữa bệnh hoặc Ủy ban nhân dân nơi gần nhất; tham gia bảo vệ hiện trường; tham gia bảo vệ tài sản của người bị nạn; cung cấp thông tin liên quan về vụ tai nạn theo yêu cầu của cơ quan có thẩm quyền.',
      'ansb': 'Chụp lại hình ảnh vụ tai nạn (nếu có thiết bị ghi hình) và nhanh chóng rời khỏi hiện trường vụ tai nạn.',
      'ansc': '',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 1,
      'pos': 2,
      'status': 'active',
    });


    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 38 - 235',
      'content': 'Khi điều khiển xe ô tô qua đường sắt không có rào chắn, không có người điều khiển giao thông, người lái xe phải xử lý như thế nào?',
      'ansa': 'Giảm tốc độ, dừng lại trước vạch dừng, quan sát cả hai phía, nếu không có tàu đi tới, tăng ga nhẹ vượt qua đường sắt.',
      'ansb': 'Nếu thấy có tàu đi tới thì dừng lại trước vạch dừng, chỉ khi tàu đi qua mới được đi.',
      'ansc': 'Cả hai ý trên.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 3,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 39 - 236',
      'content': 'Khi lái xe ô tô qua đường sắt không có rào chắn, không có người điều khiển giao thông, người lái xe thực hiện thao tác: “giảm tốc độ, dừng lại trước vạch dừng, quan sát cả hai phía, nếu không có tàu đi tới, tăng ga nhẹ vượt qua đường sắt. Nếu thấy có tàu đi tới thì dừng lại trước vạch dừng, chỉ khi tàu đi qua mới được đi” để đảm bảo an toàn là đúng hay không?',
      'ansa': 'Không đúng.',
      'ansb': 'Đúng.',
      'ansc': 'Không cần thiết, vì nếu nhìn thấy tàu còn cách xa, người lái xe có thể tăng số cao, tăng ga để cho xe nhanh chóng vượt qua đường sắt.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 3,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 40 - 237 ',
      'content': 'Khi điều khiển xe ô tô có hộp số tự động đi vào đường trơn trượt, lầy lội, người lái xe phải xử lý như thế nào để đảm bảo an toàn?',
      'ansa': 'Về số thấp, kết hợp phanh chân để giảm tốc độ.',
      'ansb': 'Giữ nguyên tay số D, kết hợp phanh đỗ để giảm tốc độ.',
      'ansc': 'Về số N (số 0), kết hợp phanh chân để giảm tốc độ.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 1,
      'pos': 3,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 41 - 238',
      'content': ' Khi động cơ ô tô đã khởi động, muốn điều chỉnh ghế của người lái, người lái xe phải để cần số ở vị trí nào?',
      'ansa': 'Vị trí N hoặc vị trí P hoặc số 0.',
      'ansb': 'Vị trí D hoặc số 1.',
      'ansc': 'Vị trí R',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 1,
      'pos': 3,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 42 - 239',
      'content': 'Khi điều khiển xe ô tô có hộp số tự động, người lái xe sử dụng chân như thế nào là đúng để bảo đảm an toàn?',
      'ansa': ' Không sử dụng chân trái; chân phải điều khiển bàn đạp phanh và bàn đạp ga.',
      'ansb': 'Chân trái điều khiển bàn đạp phanh, chân phải điều khiển bàn đạp ga.',
      'ansc': 'Không sử dụng chân phải; chân trái điều khiển bàn đạp phanh và bàn đạp ga.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 3,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 43 - 240',
      'content': 'Khi tầm nhìn bị hạn chế bởi sương mù hoặc mưa to, người lái xe phải thực hiện các thao tác nào để bảo đảm an toàn?',
      'ansa': 'Tăng tốc độ, chạy gần xe trước, nhìn đèn hậu để định hướng.',
      'ansb': 'Giảm tốc độ, chạy cách xa xe trước với khoảng cách an toàn, bật đèn sương mù và đèn chiếu gần.',
      'ansc': 'Tăng tốc độ, bật đèn pha vượt qua xe chạy trước.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 3,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 3,
      'title': 'Câu hỏi 44 - 241',
      'content': ' Khi đèn pha của xe đi ngược chiều gây chói mắt, làm giảm khả năng quan sát trên đường, người lái xe xử lý như thế nào dưới đây để bảo đảm an toàn?',
      'ansa': 'Giảm tốc độ, giữ vững tay lái, nhìn chếch sang lề đường bên phải.',
      'ansb': 'Bật đèn pha chiếu xa và giữ nguyên tốc độ.',
      'ansc': 'Tăng tốc độ, bật đèn pha đối diện xe phía trước.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 3,
      'status': 'active',
    });

    

    await db.insert('questions', {
      'topic_id': 4,
      'title': 'Câu hỏi 27 - 285',
      'content': 'Đèn phanh trên xe mô tô có tác dụng gì dưới đây?',
      'ansa': 'Có tác dụng cảnh báo cho các xe phía sau biết xe đang giảm tốc để chủ động tránh hoặc giảm tốc để tránh va chạm.',
      'ansb': 'Có tác dụng định vị vào ban đêm với các xe từ phía sau tới để tránh va chạm.',
      'ansc': 'Cả hai ý trên',
      'ansd': '',
      'ansright': 'c',
      'mandatory': 0,
      'pos': 4,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 4,
      'title': 'Câu hỏi 28 - 286',
      'image': 'assets/images/cau286.png',
      'content': 'Khi động cơ ô tô đã khởi động, bảng đồng hồ xuất hiện ký hiệu như hình vẽ dưới đây, báo hiệu tình trạng như thế nào của xe ô tô?',
      'ansa': 'Nhiệt độ nước làm mát động cơ quá ngưỡng cho phép.',
      'ansb': 'Áp suất lốp không đủ.',
      'ansc': 'Đang hãm phanh tay.',
      'ansd': 'Cần kiểm tra động cơ.',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 4,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 4,
      'title': 'Câu hỏi 29 - 287 ',
      'image': 'assets/images/cau287.png',
      'content': 'Khi động cơ ô tô đã khởi động, bảng đồng hồ xuất hiện ký hiệu như hình vẽ dưới đây, báo hiệu tình trạng như thế nào của xe ô tô?',
      'ansa': 'Báo hiệu hệ thống chống bó cứng khi phanh bị lỗi.',
      'ansb': 'Áp suất lốp không đủ.',
      'ansc': 'Đang hãm phanh tay.',
      'ansd': 'Cần kiểm tra động cơ.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 4,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 4,
      'title': 'Câu hỏi 30 - 288',
      'image': 'assets/images/cau288.png',
      'content': 'Khi động cơ ô tô đã khởi động, bảng đồng hồ xuất hiện ký hiệu như hình vẽ dưới đây, báo hiệu tình trạng như thế nào của xe ô tô?',
      'ansa': 'Báo hiệu thiếu dầu phanh.',
      'ansb': 'Áp suất lốp không đủ.',
      'ansc': 'Đang hãm phanh tay.',
      'ansd': 'Sắp hết nhiên liệu.',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 4,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 4,
      'title': 'Câu hỏi 31 - 289',
      'image': 'assets/images/cau289.png',
      'content': 'Khi động cơ ô tô đã khởi động, bảng đồng hồ xuất hiện ký hiệu như hình vẽ dưới đây, báo hiệu tình trạng như thế nào của xe ô tô?',
      'ansa': 'Báo hiệu hệ thống chống bó cứng phanh bị lỗi.',
      'ansb': 'Áp suất lốp không đủ.',
      'ansc': 'Đang hãm phanh tay.',
      'ansd': 'Sắp hết nhiên liệu.',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 4,
      'status': 'active',
    });




    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 1 - 460',
      'content': 'Biển báo dưới đây có ý nghĩa như thế nào?',
      'image': 'assets/images/cau460.png',
      'ansa': 'Chỉ dẫn khoảng cách đến làn đường cứu nạn (làn thoát xe khẩn cấp).',
      'ansb': 'Báo hiệu đường cụt phía trước.',
      'ansc': 'Báo hiệu nút giao gần nhất phía trước.',
      'ansd': 'Báo hiệu trạm dừng nghỉ phía trước.',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 2 - 461',
      'content': 'Tại đoạn đường có biển "Làn đường dành riêng cho từng loại xe" dưới đây, các phương tiện có được phép chuyển sang làn khác để đi theo hành trình mong muốn khi đến gần nơi đường bộ giao nhau hay không?',
      'image': 'assets/images/cau461.png',
      'ansa': 'Được phép chuyển sang làn khác.',
      'ansb': 'Không được phép chuyển sang làn khác, chỉ được đi trong làn quy định theo biển.',
      'ansc': '',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 3 - 462',
      'content': 'Tại đoạn đường có cắm biển dưới đây, xe tải và xe khách có được phép đi vào không?',
      'image': 'assets/images/cau462.png',
      'ansa': 'Có.',
      'ansb': 'Không.',
      'ansc': '',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 4 - 463',
      'content': 'Tại đoạn đường có cắm biển dưới đây, xe tải và xe khách có được phép đi vào không?',
      'image': 'assets/images/cau463.png',
      'ansa': 'Có.',
      'ansb': 'Không',
      'ansc': '',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 5 - 464',
      'content': 'Biển nào báo hiệu kết thúc đường cao tốc?',
      'image': 'assets/images/cau464.png',
      'ansa': 'Biển 1.',
      'ansb': 'Biển 2.',
      'ansc': 'Biển 3.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 6 - 465',
      'content': 'Biển này có ý nghĩa như thế nào?',
      'image': 'assets/images/cau465.png',
      'ansa': 'Chỉ dẫn sắp đến vị trí nhập làn xe.',
      'ansb': 'Chỉ dẫn vị trí nhập làn xe cách 250 m.',
      'ansc': 'Chỉ dẫn vị trí nhập làn cách trạm thu phí 250 m.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 7 - 466',
      'content': 'Biển nào chỉ dẫn nhập làn xe?',
      'image': 'assets/images/cau466.png',
      'ansa': 'Biển 1.',
      'ansb': 'Biển 2.',
      'ansc': 'Cả hai biển.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 6,
      'title': 'Câu hỏi 8 - 467',
      'content': 'Biển này có ý nghĩa như thế nào?',
      'image': 'assets/images/cau467.png',
      'ansa': 'Bắt đầu đường cao tốc.',
      'ansb': 'Chỉ dẫn địa giới đường cao tốc, chiều dài đường cao tốc.',
      'ansc': 'Tên và ký hiệu đường cao tốc, giá trị hạn chế tốc độ tối đa và tối thiểu.',
      'ansd': 'Ý 1 và ý 3.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 9 - 468',
      'content': 'Ý nghĩa các biểu tượng ghi trên biển chỉ dẫn là như thế nào?',
      'image': 'assets/images/cau468.png',
      'ansa': 'Xăng dầu, ăn uống, thông tin, sửa chữa xe.',
      'ansb': 'Xăng dầu, ăn uống, nhà nghỉ, sửa chữa xe.',
      'ansc': 'Xăng dầu, ăn uống, cấp cứu, sửa chữa xe.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 10 - 469',
      'content': 'Biển này có ý nghĩa như thế nào?',
      'image': 'assets/images/cau469.png',
      'ansa': 'Chỉ dẫn đến trạm kiểm tra tải trọng xe.',
      'ansb': 'Chỉ dẫn hướng rẽ vào nơi đặt trạm kiểm tra tải trọng xe.',
      'ansc': 'Chỉ dẫn khoảng cách đến trạm kiểm tra tải trọng xe cách 750 m.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 11 - 470',
      'content': 'Trên đường cao tốc, gặp biển nào thì người lái xe đi theo hướng bên trái để tránh chướng ngại vật?',
      'image': 'assets/images/cau470.png',
      'ansa': 'Biển 1.',
      'ansb': 'Biển 2.',
      'ansc': 'Biển 3.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 12 - 471',
      'content': 'Trên đường cao tốc, gặp biển nào thì người lái xe đi theo hướng bênphải để tránh chướng ngại vật?',
      'image': 'assets/images/cau470.png',
      'ansa': 'Biển 1.',
      'ansb': 'Biển 2.',
      'ansc': 'Biển 3.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 13 - 472',
      'content': 'Trên đường cao tốc, gặp biển nào thì người lái xe đi được cả hai hướng (bên trái hoặc bên phải) để tránh chướng ngại vật?',
      'image': 'assets/images/cau470.png',
      'ansa': 'Biển 1.',
      'ansb': 'Biển 2.',
      'ansc': 'Biển 3.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 14 - 473',
      'content': 'Trên đường cao tốc, gặp biển nào người lái xe phải chú ý đổi hướng đi khi sắp vào đường cong nguy hiểm?',
      'image': 'assets/images/cau473.png',
      'ansa': 'Biển 1 và biển 2.',
      'ansb': 'Biển 1 và biển 3.',
      'ansc': 'Biển 2.',
      'ansd': 'Biển 3.',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 15 - 474',
      'content': 'Biển nào chỉ dẫn người lái xe đi được cả hai hướng?',
      'image': 'assets/images/cau474.png',
      'ansa': 'Biển 1.',
      'ansb': 'Biển 2.',
      'ansc': '',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 16 - 475',
      'content': 'Biển này có ý nghĩa như thế nào?',
      'image': 'assets/images/cau475.png',
      'ansa': 'Chỉ dẫn chướng ngại vật phía trước để cảnh báo phía trước có sự cản trở lưu thông bình thường (nằm bên trong phần xe chạy hay ngay sát phần đường xe chạy) và chỉ dẫn hướng đi qua đó cần đặt biển.',
      'ansb': 'Chỉ dẫn hướng rẽ để nhắc người điều khiển phương tiện chuẩn bị đổi hướng đi khi sắp vào đường cong nguy hiểm, có bán kính cong nhỏ.',
      'ansc': '',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 17 - 476',
      'content': 'Vạch mũi tên chỉ hướng trên mặt đường nào dưới đây cho phép xe chỉ được đi thẳng và rẽ phải?',
      'image': 'assets/images/cau476.png',
      'ansa': 'Vạch 1.',
      'ansb': 'Vạch 2 và vạch 3.',
      'ansc': 'Vạch 3.',
      'ansd': 'Vạch 1 và vạch 2.',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 18 - 477',
      'content': 'Vạch kẻ đường nào dưới đây là vạch phân chia các làn xe cùng chiều?',
      'image': 'assets/images/cau477.png',
      'ansa': 'Vạch 1.',
      'ansb': 'Vạch 2.',
      'ansc': 'Vạch 3.',
      'ansd': 'Vạch 1 và vạch 2.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 19 - 478',
      'content': 'Vạch kẻ đường nào dưới đây là vạch phân chia hai chiều xe chạy (vạch tim đường), xe không được lấn làn, không được đè lên vạch?',
      'image': 'assets/images/cau478.png',
      'ansa': 'Vạch 1.',
      'ansb': 'Vạch 2.',
      'ansc': 'Vạch 3.',
      'ansd': 'Cả ba vạch.',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 20 - 479',
      'content': 'Vạch kẻ đường nào dưới đây là vạch phân chia hai chiều xe chạy (vạch tim đường)?',
      'image': 'assets/images/cau479.png',
      'ansa': 'Vạch 1.',
      'ansb': 'Vạch 2.',
      'ansc': 'Vạch 3.',
      'ansd': 'Vạch 1 và vạch 3.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 21 - 480',
      'content': 'Theo hướng mũi tên, xe nào được quyền đi trước?',
      'image': 'assets/images/cau480.png',
      'ansa': 'Phân chia hai chiều xe chạy ngược chiều nhau.',
      'ansb': 'Phân chia các làn xe chạy cùng chiều nhau.',
      'ansc': '',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 22 - 481',
      'content': 'Các vạch dưới đây có tác dụng như thế nào?',
      'image': 'assets/images/cau481.png',
      'ansa': 'Phân chia hai chiều xe chạy ngược chiều nhau.',
      'ansb': 'Phân chia các làn xe chạy cùng chiều nhau.',
      'ansc': '',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 23 - 482',
      'content': 'Khi gặp vạch kẻ đường nào các xe được phép đè vạch?',
      'image': 'assets/images/cau482.png',
      'ansa': 'Vạch 1.',
      'ansb': 'Vạch 2.',
      'ansc': 'Vạch 3.',
      'ansd': 'Vạch 1 và vạch 3.',
      'ansright': 'D',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 24 - 483',
      'content': 'Vạch dưới đây có tác dụng như thế nào?',
      'image': 'assets/images/cau483.png',
      'ansa': 'Để xác định làn đường.',
      'ansb': 'Báo hiệu người lái xe chỉ được phép đi thẳng.',
      'ansc': 'Dùng để xác định khoảng cách giữa các phương tiện trên đường.',
      'ansd': '',
      'ansright': 'C',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 25 - 484',
      'content': 'Vạch dưới đây có ý nghĩa như thế nào?',
      'image': 'assets/images/cau484.png',
      'ansa': 'Báo cho người điều khiển không được dừng phương tiện trong phạm vi phần mặt đường có bố trí vạch để tránh ùn tắc giao thông.',
      'ansb': 'Báo hiệu sắp đến chỗ có bố trí vạch đi bộ qua đường.',
      'ansc': 'Dùng để xác định khoảng cách giữa các phương tiện trên đường.',
      'ansd': '',
      'ansright': 'B',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

    await db.insert('questions', {
      'topic_id': 5,
      'title': 'Câu hỏi 26 - 485',
      'content': 'Vạch dưới đây có ý nghĩa như thế nào?',
      'image': 'assets/images/cau485.png',
      'ansa': 'Vị trí dừng xe của các phương tiện vận tải hành khách công cộng.',
      'ansb': 'Báo cho người điều khiển được dừng phương tiện trong phạm vi phần mặt đường có bố trí vạch để tránh ùn tắc giao thông.',
      'ansc': 'Dùng để xác định vị trí giữa các phương tiện trên đường.',
      'ansd': '',
      'ansright': 'A',
      'mandatory': 0,
      'pos': 5,
      'status': 'active',
    });

  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Dùng để cập nhật database khi nâng version
  }
  // ---------------- CRUD Methods ----------------
  // Lịch sử bài thi
  Future<int> insertExamHistory({
    required int correctCount,
    required int totalQuestions,
    required bool passed,
    required Map<int, String> answers,
  }) async {
    final db = await database;
    final date = DateTime.now().toIso8601String();

    final historyId = await db.insert('exam_history', {
      'date': date,
      'score': correctCount,
      'total_questions': totalQuestions,
      'passed': passed ? 1 : 0,
    });

    for (var entry in answers.entries) {
      await db.insert('exam_answers', {
        'history_id': historyId,
        'question_id': entry.key,
        'answer': entry.value,
      });
    }

    return historyId;
  }
  Future<List<Map<String, dynamic>>> getExamHistory() async {
    final db = await database;
    return await db.query('exam_history', orderBy: 'date DESC');
  }

  // Lấy danh sách Topics
  Future<List<Map<String, dynamic>>> getTopics() async {
    final db = await database;
    return await db.query('topics', orderBy: 'pos');
  }

  // Lấy câu hỏi theo Topic
  Future<List<Map<String, dynamic>>> getQuestionsByTopicId(int topicId) async {
    final db = await database;
    return await db.query(
      'questions',
      where: 'topic_id = ?',
      whereArgs: [topicId],
      orderBy: 'pos',
    );
  }

  Future<List<Map<String, dynamic>>> getExamQuestions() async {
    final db = await database;
    List<Map<String, dynamic>> exam = [];
    final int totalQuestionsNeeded = 30; // Tổng số câu hỏi cần có

    // Lấy tất cả các chủ đề
    final topics = await db.query('topics', orderBy: 'pos');
    if (topics.isEmpty) return [];

    // 1. Lấy một số câu hỏi cơ sở từ mỗi chủ đề
    int baseCountPerTopic = 5; // Bắt đầu với 5 câu hỏi mỗi chủ đề

    for (var topic in topics) {
      final topicId = topic['id'] as int;
      final qs = await db.query(
        'questions',
        where: 'topic_id = ?',
        whereArgs: [topicId],
        orderBy: 'RANDOM()', // Lấy ngẫu nhiên
        limit: baseCountPerTopic,
      );
      exam.addAll(qs);
    }

    // 2. Kiểm tra xem cần bổ sung bao nhiêu câu nữa
    int questionsNeeded = totalQuestionsNeeded - exam.length;

    // 3. Nếu thiếu, lấy thêm các câu hỏi ngẫu nhiên từ toàn bộ kho
    if (questionsNeeded > 0) {
      final remainingQuestions = await db.query(
        'questions',
        where: 'id NOT IN (${exam.map((q) => q['id']).join(',')})', // Loại trừ các câu đã có
        orderBy: 'RANDOM()',
        limit: questionsNeeded,
      );
      exam.addAll(remainingQuestions);
    }

    // 4. Trộn ngẫu nhiên danh sách cuối cùng để các câu hỏi không bị theo thứ tự chủ đề
    exam.shuffle();

    return exam;
  }
  // Thêm kết quả thi
  Future<int> insertResult(Map<String, dynamic> result) async {
    final db = await database;
    return await db.insert('results', result);
  }
}