import 'package:flutter/material.dart';

class LanguageLogic extends ChangeNotifier {
  Locale _currentLocale = const Locale('en');

  Locale get currentLocale => _currentLocale;

  void changeLanguage(Locale newLocale) {
    _currentLocale = newLocale;
    notifyListeners();
  }

  // --- THE DICTIONARY ---
  final Map<String, Map<String, String>> _localizedValues = {
    'en': {

      // --- Home Screen ---
      'hello': 'Hello',
      'find_place': 'Find your \nperfect place',
      'search_btn': 'Search',
      'explore_units': 'Explore our units',
      'view_all': 'View All',
      'no_rooms': 'No rooms available',
      'select_dates': 'Select dates',
      'guests_label': 'guests',
      'per_night': '/night',

      // Trip Filter Modal
      'trip_title': 'When’s your trip?',
      'check_in': 'Check-in',
      'check_out': 'Check-out',
      'guest': 'Guest',
      'available_room': 'Available Room', // SIMULATED CR-03
      'no_rooms_for_dates': 'No rooms available for these dates.', // SIMULATED CR-03
      'clear': 'Clear',
      'done': 'Done',
      'adults': 'Adults',
      'adults_desc': 'Ages 13 or above',
      'children': 'Children',
      'children_desc': 'Ages 2-12',
      'infants': 'Infants',
      'infants_desc': 'Under 2',
      // Weekdays
      'sun': 'Sun', 'mon': 'Mon', 'tue': 'Tue', 'wed': 'Wed', 'thu': 'Thu', 'fri': 'Fri', 'sat': 'Sat',

      // View All Screen
      'browse_units': 'Browse our units',
      'sort': 'Sort',
      'categories': 'Categories',
      'no_filter_match': 'No rooms match your filters',
      'select': 'Select',

      // Sort Options
      'sort_low_high': 'Price: Low to High',
      'sort_high_low': 'Price: High to Low',
      'sort_rating': 'Rating',

      // Category Options (Must match your DB data meaning)
      'cat_single': 'Single',
      'cat_standard': 'Standard',
      'cat_deluxe': 'Deluxe',
      'cat_family': 'Family',
      'cat_suite': 'Suite',

      // Unit Details Screen
      'property_facilities': 'Property Facilities',
      'description': 'Description',
      'reviews': 'reviews',
      'price_label': 'Price',
      'book_now': 'Book Now',
      'read_more': 'Read more',
      'read_less': 'Read less',
      'bedrooms': 'bedrooms',
      'bath': 'bath',
      'untitled_unit': 'Untitled Unit',
      'no_location': 'No location provided',
      // Facilities
      'wifi': 'Wifi',
      'pool': 'Pool',
      'tv': 'TV',
      'ac': 'AC',
      'gym': 'Gym',
      'karaoke_set': 'Karaoke Set',
      'balcony': 'Balcony',
      'mini_bar': 'Mini Bar',

      // Request Booking Screen
      'request_booking': 'Request booking',
      'your_booking': 'Your Booking',
      'select_date': 'Select date',
      'change': 'Change',
      'payment': 'Payment',
      'show_qr': 'Show QR/Bank Details',
      'upload_proof': 'Upload your proof of payment',
      'select_file': 'Select file',
      'total_amount': 'Total amount',
      'submit_booking': 'Submit Booking',
      'image_too_large': 'Image too large. Please choose a smaller screenshot.',
      'booking_submitted': 'Booking request submitted',
      'booking_failed': 'Failed to submit booking',
      'please_select_dates': 'Please select valid dates',
      'please_upload_proof': 'Please upload payment proof',

      // User Booking Screen
      'bookings_title': 'Bookings',
      'upcoming': 'Upcoming',
      'past': 'Past',
      'no_bookings': 'No bookings found',
      'no_upcoming': 'No upcoming bookings',
      'no_past': 'No past bookings',
      'view_details': 'View Details',
      'booking_id': 'Booking ID',
      'booking_date': 'Booking Date',

      // --- Booking Details Screen ---
      'booking_details': 'Booking Details',
      'status': 'Status',
      'price_details': 'Price details',
      'service_fee': 'Service fee',
      'total_price': 'Total price',
      'cancel_booking': 'Cancel Booking',
      'download_invoice': 'Download Invoice',
      'generating_invoice': 'Generating Invoice...',
      'unit_not_found': 'This unit no longer exists',
      'cancel_dialog_title': 'Cancel Booking?',
      'cancel_dialog_desc': 'Are you sure you want to cancel this booking? This action cannot be undone.',
      'keep_booking': 'No, Keep it',
      'confirm_cancel': 'Yes, Cancel',
      'booking_cancelled_msg': 'Booking cancelled successfully.',
      'cancel_failed_msg': 'Failed to cancel',
      'invoice_error': 'Error generating invoice',
      'guest_simple': 'Guest',
      'night_label': 'night',
      'room_label': 'room',
      'bath_label': 'bath',

      // User Fav Screen
      'please_login': 'Please log in first',
      'no_favorites': 'No favorites added yet ❤️',

      // Profile Screen
      'profile_title': 'My Profile',
      'general_section': 'General',
      'language': 'Language',
      'favorite': 'Favourite',
      'preferences': 'Preferences',
      'legal': 'Legal & Policies',
      'help': 'Help & Support',
      'delete_account': 'Delete Account',
      'logout': 'Logout',
      'cancel': 'Cancel',
      'select_language': 'Select Language',

      // Edit Profile Screen (NEW)
      'edit_profile_title': 'Edit Profile',
      'change_avatar': 'Change Avatar',
      'customize_avatar': 'Customize Avatar',
      'avatar_style': 'Avatar Style',
      'shuffle': 'Shuffle',
      'save': 'Save',
      'name': 'Name',
      'email': 'Email',
      'password': 'Password',
      'phone_number': 'Phone Number',
      'not_set': 'Not set',
      'edit_name': 'Edit Name',
      'edit_phone': 'Edit Phone Number',
      'change_password': 'Change Password',
      'current_password': 'Current Password',
      'new_password': 'New Password',
      'confirm_password': 'Confirm New Password',
      'change_email': 'Change Email',
      'new_email': 'New Email',
      'update_success': 'Updated successfully',
      'update_failed': 'Update failed',
      'field_required': 'All fields are required',
      'password_mismatch': 'New passwords do not match',
      'password_min_len': 'Password must be at least 6 characters',
      'email_sent_msg': 'Verification email sent. Please verify to complete.',
      'google_account': 'Google',
      'logout_desc': 'Your profile information will be saved to make things easier when you return. See you again!',
      'delete_desc': 'This action is permanent. All your data will be deleted and cannot be recovered.',
      'delete_confirm': 'Delete',
      'reauth_title': 'Re-authentication Required',
      'reauth_desc': 'Please log in again before deleting your account.',
      'ok': 'OK',

    },
    'ms': {

      // --- Home Screen ---
      'hello': 'Halo',
      'find_place': 'Cari penginapan \nsempurna anda',
      'search_btn': 'Cari',
      'explore_units': 'Terokai unit kami',
      'view_all': 'Lihat Semua',
      'no_rooms': 'Tiada bilik tersedia',
      'select_dates': 'Pilih tarikh',
      'guests_label': 'tetamu',
      'per_night': '/malam',

      // Trip Filter Modal
      'trip_title': 'Bila perjalanan anda?',
      'check_in': 'Daftar masuk',
      'check_out': 'Daftar keluar',
      'guest': 'Tetamu',
      'available_room': 'Bilik Tersedia', // SIMULATED CR-03
      'no_rooms_for_dates': 'Tiada bilik tersedia untuk tarikh ini.', // SIMULATED CR-03
      'clear': 'Padam',
      'done': 'Selesai',
      'adults': 'Dewasa',
      'adults_desc': 'Umur 13 ke atas',
      'children': 'Kanak-kanak',
      'children_desc': 'Umur 2-12',
      'infants': 'Bayi',
      'infants_desc': 'Bawah 2',
// Weekdays
      'sun': 'Ahad', 'mon': 'Isnin', 'tue': 'Selasa', 'wed': 'Rabu', 'thu': 'Khamis', 'fri': 'Jumaat', 'sat': 'Sabtu',

      // View All Screen
      'browse_units': 'Lihat unit kami',
      'sort': 'Susun',
      'categories': 'Kategori',
      'no_filter_match': 'Tiada bilik sepadan dengan penapis',
      'select': 'Pilih',

      // Sort Options
      'sort_low_high': 'Harga: Rendah ke Tinggi',
      'sort_high_low': 'Harga: Tinggi ke Rendah',
      'sort_rating': 'Penilaian',

      // Category Options
      'cat_single': 'Single',
      'cat_standard': 'Standard',
      'cat_deluxe': 'Deluxe',
      'cat_suite': 'Suite',
      'cat_family': 'Keluarga',


      // Unit Details Screen
      'property_facilities': 'Kemudahan Hartanah',
      'description': 'Penerangan',
      'reviews': 'ulasan',
      'price_label': 'Harga',
      'book_now': 'Tempah Sekarang',
      'read_more': 'Baca lebih lanjut',
      'read_less': 'Baca kurang',
      'bedrooms': 'bilik tidur',
      'bath': 'bilik mandi',
      'untitled_unit': 'Unit Tanpa Tajuk',
      'no_location': 'Tiada lokasi disediakan',
      // Facilities
      'wifi': 'Wifi',
      'pool': 'Kolam',
      'TV': 'TV',
      'ac': 'Aircond',
      'gym': 'Gim',
      'karaoke_set': 'Karaoke Set',
      'balcony': 'Balkoni',
      'mini_bar': 'Bar Mini',

      // Request Booking Screen
      'request_booking': 'Minta Tempahan',
      'your_booking': 'Tempahan Anda',
      'select_date': 'Pilih tarikh',
      'change': 'Ubah',
      'payment': 'Bayaran',
      'show_qr': 'Tunjukkan QR/Butiran Bank',
      'upload_proof': 'Muat naik bukti pembayaran anda',
      'select_file': 'Pilih fail',
      'total_amount': 'Jumlah amaun',
      'submit_booking': 'Hantar Tempahan',
      'image_too_large': 'Imej terlalu besar. Sila pilih tangkapan skrin yang lebih kecil.',
      'booking_submitted': 'Permintaan tempahan dihantar',
      'booking_failed': 'Gagal menghantar tempahan',
      'please_select_dates': 'Sila pilih tarikh yang sah',
      'please_upload_proof': 'Sila muat naik bukti pembayaran',

      // User Booking Screen
      'bookings_title': 'Tempahan',
      'upcoming': 'Akan Datang',
      'past': 'Lepas',
      'no_bookings': 'Tiada tempahan ditemui',
      'no_upcoming': 'Tiada tempahan akan datang',
      'no_past': 'Tiada tempahan lepas',
      'view_details': 'Lihat Butiran',
      'booking_id': 'ID Tempahan',
      'booking_date': 'Tarikh Tempahan',

      // --- Booking Details Screen ---
      'booking_details': 'Butiran Tempahan',
      'status': 'Status',
      'price_details': 'Butiran harga',
      'service_fee': 'Caj perkhidmatan',
      'total_price': 'Jumlah harga',
      'cancel_booking': 'Batal Tempahan',
      'download_invoice': 'Muat Turun Invois',
      'generating_invoice': 'Menjana Invois...',
      'unit_not_found': 'Unit ini tidak lagi wujud',
      'cancel_dialog_title': 'Batal Tempahan?',
      'cancel_dialog_desc': 'Adakah anda pasti mahu membatalkan tempahan ini? Tindakan ini tidak boleh dikembalikan.',
      'keep_booking': 'Tidak, Simpan',
      'confirm_cancel': 'Ya, Batal',
      'booking_cancelled_msg': 'Tempahan berjaya dibatalkan.',
      'cancel_failed_msg': 'Gagal membatalkan',
      'invoice_error': 'Ralat menjana invois',
      'guest_simple': 'Tetamu',
      'night_label': 'malam',
      'room_label': 'bilik',
      'bath_label': 'bilik mandi',

      // User Fav Screen
      'please_login': 'Sila log masuk dahulu',
      'no_favorites': 'Tiada kegemaran ditambah lagi ❤️',

      // Profile Screen
      'profile_title': 'Profil Saya',
      'general_section': 'Umum',
      'language': 'Bahasa',
      'favorite': 'Kegemaran',
      'preferences': 'Pilihan',
      'legal': 'Undang-undang & Polisi',
      'help': 'Bantuan & Sokongan',
      'delete_account': 'Padam Akaun',
      'logout': 'Log Keluar',
      'cancel': 'Batal',
      'select_language': 'Pilih Bahasa',

      // Edit Profile Screen (NEW)
      'edit_profile_title': 'Sunting Profil',
      'change_avatar': 'Tukar Avatar',
      'customize_avatar': 'Suaikan Avatar',
      'avatar_style': 'Gaya Avatar',
      'shuffle': 'Rombak',
      'save': 'Simpan',
      'name': 'Nama',
      'email': 'Emel',
      'password': 'Kata Laluan',
      'phone_number': 'No. Telefon',
      'not_set': 'Belum tetapkan',
      'edit_name': 'Sunting Nama',
      'edit_phone': 'Sunting No. Telefon',
      'change_password': 'Tukar Kata Laluan',
      'current_password': 'Kata Laluan Semasa',
      'new_password': 'Kata Laluan Baru',
      'confirm_password': 'Sahkan Kata Laluan',
      'change_email': 'Tukar Emel',
      'new_email': 'Emel Baru',
      'update_success': 'Berjaya dikemaskini',
      'update_failed': 'Gagal dikemaskini',
      'field_required': 'Semua ruang diperlukan',
      'password_mismatch': 'Kata laluan baru tidak sepadan',
      'password_min_len': 'Kata laluan mesti sekurang-kurangnya 6 aksara',
      'email_sent_msg': 'Emel pengesahan dihantar. Sila sahkan untuk melengkapkan.',
      'google_account': 'Google',

      'logout_desc': 'Maklumat profil anda akan disimpan untuk memudahkan urusan apabila anda kembali. Jumpa lagi!',
      'delete_desc': 'Tindakan ini kekal. Semua data anda akan dipadam dan tidak boleh dipulihkan.',
      'delete_confirm': 'Padam',
      'reauth_title': 'Pengesahan Semula Diperlukan',
      'reauth_desc': 'Sila log masuk semula sebelum memadam akaun anda.',
      'ok': 'OK',
    },
    'zh': {

      // --- Home Screen ---
      'hello': '你好',
      'find_place': '寻找您的理想住宿',
      'search_btn': '搜索',
      'explore_units': '探索我们的住宿',
      'view_all': '查看全部',
      'no_rooms': '没有可用房间',
      'select_dates': '选择日期',
      'guests_label': '位客人',
      'per_night': '/晚',

      // Trip Filter Modal
      'trip_title': '您的行程是？',
      'check_in': '入住',
      'check_out': '退房',
      'guest': '客人',
      'available_room': '可用房间', // SIMULATED CR-03
      'no_rooms_for_dates': '所选日期没有可用房间。', // SIMULATED CR-03
      'clear': '清除',
      'done': '完成',
      'adults': '成人',
      'adults_desc': '13岁或以上',
      'children': '儿童',
      'children_desc': '2-12岁',
      'infants': '婴儿',
      'infants_desc': '2岁以下',
// Weekdays
      'sun': '日', 'mon': '一', 'tue': '二', 'wed': '三', 'thu': '四', 'fri': '五', 'sat': '六',

      // View All Screen
      'browse_units': '浏览我们的单位',
      'sort': '排序',
      'categories': '类别',
      'no_filter_match': '没有符合筛选条件的房间',
      'select': '选择',

      // Sort Options
      'sort_low_high': '价格：从低到高',
      'sort_high_low': '价格：从高到低',
      'sort_rating': '评分',

      // Category Options
      'cat_single': '床房',
      'cat_standard': '标准大床房',
      'cat_deluxe': '豪华双床房',
      'cat_family': '家庭房',
      'cat_suite': '整套单位',

      // Unit Details Screen
      'property_facilities': '房源设施',
      'description': '描述',
      'reviews': '条评价',
      'price_label': '价格',
      'book_now': '立即预订',
      'read_more': '阅读更多',
      'read_less': '收起',
      'bedrooms': '间卧室',
      'bath': '间浴室',
      'untitled_unit': '无标题单位',
      'no_location': '未提供位置',
      // Facilities
      'wifi': '无线网络',
      'pool': '游泳池',
      'tv': '海',
      'ac': '空调',
      'gym': '健身房',
      'karaoke_set': '提交预订',
      'balcony': '无标',
      'mini_bar': '日期',

      // Request Booking Screen
      'request_booking': '申请预订',
      'your_booking': '您的预订',
      'select_date': '选择日期',
      'change': '更改',
      'payment': '付款',
      'show_qr': '显示二维码/银行详情',
      'upload_proof': '上传您的付款证明',
      'select_file': '选择文件',
      'total_amount': '总金额',
      'submit_booking': '提交预订',
      'image_too_large': '图片过大。请选择较小的截图。',
      'booking_submitted': '预订申请已提交',
      'booking_failed': '提交预订失败',
      'please_select_dates': '请选择有效日期',
      'please_upload_proof': '请上传付款证明',

      // User Booking Screen
      'bookings_title': '预订',
      'upcoming': '即将到来',
      'past': '已完成',
      'no_bookings': '未找到预订',
      'no_upcoming': '没有即将到来的预订',
      'no_past': '没有过去的预订',
      'view_details': '查看详情',
      'booking_id': '预订 ID',
      'booking_date': '预订日期',

      // --- Booking Details Screen ---
      'booking_details': '预订详情',
      'status': '状态',
      'price_details': '价格详情',
      'service_fee': '服务费',
      'total_price': '总价',
      'cancel_booking': '取消预订',
      'download_invoice': '下载发票',
      'generating_invoice': '正在生成发票...',
      'unit_not_found': '此单位不再存在',
      'cancel_dialog_title': '取消预订？',
      'cancel_dialog_desc': '您确定要取消此预订吗？此操作无法撤销。',
      'keep_booking': '不，保留',
      'confirm_cancel': '是，取消',
      'booking_cancelled_msg': '预订已成功取消。',
      'cancel_failed_msg': '取消失败',
      'invoice_error': '生成发票时出错',
      'guest_simple': '客人',
      'night_label': '晚',
      'room_label': '房间',
      'bath_label': '浴室',

      // User Fav Screen
      'please_login': '请先登录',
      'no_favorites': '尚未添加收藏 ❤️',

      // Profile Screen
      'profile_title': '我的个人资料',
      'general_section': '常规',
      'language': '语言',
      'favorite': '收藏',
      'preferences': '偏好',
      'legal': '法律与政策',
      'help': '帮助与支持',
      'delete_account': '删除帐户',
      'logout': '登出',
      'cancel': '取消',
      'select_language': '选择语言',

      // Edit Profile Screen (NEW)
      'edit_profile_title': '编辑个人资料',
      'change_avatar': '更改头像',
      'customize_avatar': '自定义头像',
      'avatar_style': '头像风格',
      'shuffle': '随机',
      'save': '保存',
      'name': '姓名',
      'email': '电子邮件',
      'password': '密码',
      'phone_number': '电话号码',
      'not_set': '未设置',
      'edit_name': '编辑姓名',
      'edit_phone': '编辑电话号码',
      'change_password': '更改密码',
      'current_password': '当前密码',
      'new_password': '新密码',
      'confirm_password': '确认新密码',
      'change_email': '更改电子邮件',
      'new_email': '新电子邮件',
      'update_success': '更新成功',
      'update_failed': '更新失败',
      'field_required': '所有字段均为必填项',
      'password_mismatch': '新密码不匹配',
      'password_min_len': '密码必须至少 6 个字符',
      'email_sent_msg': '验证邮件已发送。请验证以完成更改。',
      'google_account': '谷歌',

      'logout_desc': '您的个人资料将被保存，以便您下次回来时更加方便。再见！',
      'delete_desc': '此操作是永久性的。您的所有数据将被删除且无法恢复。',
      'delete_confirm': '删除',
      'reauth_title': '需要重新验证',
      'reauth_desc': '请在删除帐户前重新登录。',
      'ok': '确定',
    },
  };

  String translate(String key) {
    return _localizedValues[_currentLocale.languageCode]?[key] ?? key;
  }
}

final LanguageLogic languageLogic = LanguageLogic();