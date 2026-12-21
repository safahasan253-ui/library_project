/* ==========================================================================
   TRANSLATIONS  (English / Arabic)
   --------------------------------------------------------------------------
   * Views mark text with  data-i18n="key"  (or data-i18n-placeholder / -title).
   * JavaScript uses  App.t('key')  or  App.t('key', { n: 3 })  for "{n}".
   * To add a language string: add the same key to BOTH objects below.
   * Missing Arabic keys fall back to English, then to the key itself.
   * The language button in the top bar flips <html lang dir> and re-renders.
   ========================================================================== */
window.I18N = {

  /* ===================================================================== */
  en: {
    'app.name': 'Book Lending',

    /* roles */
    'role.owner': 'Owner', 'role.user': 'Borrower',

    /* navigation */
    'nav.dashboard': 'Dashboard', 'nav.users': 'Users',
    'nav.books': 'Books', 'nav.orders': 'Orders', 'nav.reports': 'Reports',
    'nav.addBook': 'Add a book',
    'nav.browse': 'Browse books', 'nav.newOrder': 'New order', 'nav.myOrders': 'My orders',
    'nav.favorites': 'Favorites', 'nav.logout': 'Sign out', 'nav.notifications': 'Notifications',

    /* sign in */
    'auth.title': 'Sign in',
    'auth.subtitle': 'Use the phone number you registered with in the app.',
    'auth.phone': 'Phone number', 'auth.phonePlaceholder': '+963 9XX XXX XXX',
    'auth.password': 'Password', 'auth.submit': 'Sign in',
    'auth.required': 'Please enter your phone number and password.',
    'auth.unknownRole': 'This account cannot open the dashboard.',
    'auth.noAccountHint': 'No account yet? Create one from the mobile app first.',

    /* common */
    'common.language': 'Language', 'common.theme': 'Light / dark theme', 'common.menu': 'Menu', 'common.collapseMenu': 'Collapse / expand menu',
    'common.actions': 'Actions', 'common.name': 'Name', 'common.phone': 'Phone', 'common.status': 'Status',
    'common.save': 'Save', 'common.cancel': 'Cancel', 'common.edit': 'Edit', 'common.remove': 'Remove',
    'common.back': 'Back', 'common.viewAll': 'View all', 'common.loading': 'Loading...',
    'common.noData': 'Nothing to show yet.',
    'common.allCategories': 'All categories', 'common.allStatuses': 'All statuses',
    'common.active': 'Active', 'common.inactive': 'Inactive',
    'common.activate': 'Activate', 'common.deactivate': 'Deactivate',
    'common.daysLeft': '{n} days left', 'common.overdue': 'Overdue {n} d',
    'form.required': 'Please fill in all required fields.',

    /* toasts */
    'toast.apiMissing': 'API endpoint not assigned yet: {key}',
    'toast.error': 'Something went wrong. Please try again.',
    'toast.network': 'Network error. Check your connection.',
    'toast.saved': 'Saved.',
    'notif.empty': 'No notifications.',

    /* statuses */
    'status.preparing': 'Preparing', 'status.shipped': 'Shipped', 'status.received': 'Received',
    'status.unpaid': 'Unpaid', 'status.paid': 'Paid',

    /* books */
    'book.name': 'Book name', 'book.category': 'Category', 'book.author': 'Author',
    'book.quantity': 'Quantity', 'book.price': 'Price', 'book.description': 'Description',
    'book.outOfStock': 'Out of stock', 'book.available': '{n} available', 'book.favorite': 'Favorite',
    'books.searchPlaceholder': 'Search by book name, author or category',

    /* orders */
    'order.borrower': 'Borrower', 'order.books': 'Books', 'order.location': 'Location',
    'order.status': 'Order status', 'order.payment': 'Payment',
    'order.returnDate': 'Return date', 'order.returnBy': 'return by',
    'order.pickReturnDate': 'Choose a return date for every book.',
    'order.addressPlaceholder': 'Street, building, city...',
    'order.useMyLocation': 'Use my current location',
    'order.geoSaved': 'Location captured.', 'order.geoDenied': 'Location permission denied.',
    'order.geoUnsupported': 'Location is not supported by this browser.',
    'order.locationRequired': 'Please enter your address or share your location.',
    'order.payMethod': 'Payment method', 'order.payCash': 'Cash', 'order.payTransfer': 'Bank transfer', 'order.payCard': 'Card',
    'order.payDetails': 'Payment details', 'order.payDetailsPlaceholder': 'Reference number, notes...',

    /* reports */
    'reports.from': 'From', 'reports.to': 'To', 'reports.apply': 'Apply',
    'reports.borrowedTitle': 'Borrowed books', 'reports.ordersTitle': 'Orders',
    'reports.subOwner': 'Borrowed books and orders across the whole app.',
    'reports.subUser': 'Your borrowed books and orders.',

    /* users page */
    'users.search': 'Search by name or phone', 'users.joined': 'Joined',

    /* owner */
    'owner.dashTitle': 'Dashboard', 'owner.dashSub': 'Manage books, orders, users and reports in one place.',
    'owner.statUsers': 'Borrowers', 'owner.recentOrders': 'Recent orders', 'owner.statBooks': 'Books', 'owner.statPending': 'Pending orders', 'owner.statLoans': 'Active loans', 'owner.statUnpaid': 'Unpaid orders',
    'owner.booksSub': 'Search, review and edit all the books.',
    'owner.editBook': 'Edit book',
    'owner.ordersSub': 'Update the delivery status and payment status of each order.',
    'owner.stockNote': 'When an order is marked as "Shipped", the stock of its books is reduced automatically.',

    /* user (borrower) */
    'user.browseTitle': 'Find your next book', 'user.browseSub': 'Browse the library by category or search by name.',
    'user.bookDetails': 'Book details', 'user.addToOrder': 'Add to my order', 'user.addedToOrder': 'Added to your order.',
    'user.addFavorite': 'Add to favorites', 'user.removeFavorite': 'Remove from favorites',
    'user.newOrderSub': 'Review your books, set return dates and send the order for approval.',
    'user.orderBooks': 'Books in this order', 'user.deliveryPayment': 'Delivery and payment',
    'user.cartEmpty': 'Your order is empty. Add books first.', 'user.sendOrder': 'Send order',
    'user.orderSent': 'Order sent for approval.',
    'user.ordersSub': 'Track your orders and see how many days are left to return each book.',
    'user.favoritesSub': 'Books you saved for later.', 'user.noFavorites': 'No favorite books yet.'
  },

  /* ===================================================================== */
  ar: {
    'app.name': 'استعارة الكتب',

    'role.owner': 'المالك', 'role.user': 'مستعير',

    'nav.dashboard': 'لوحة التحكم', 'nav.users': 'المستخدمون',
    'nav.books': 'الكتب', 'nav.orders': 'الطلبات', 'nav.reports': 'التقارير',
    'nav.addBook': 'إضافة كتاب',
    'nav.browse': 'تصفّح الكتب', 'nav.newOrder': 'طلب جديد', 'nav.myOrders': 'طلباتي',
    'nav.favorites': 'المفضلة', 'nav.logout': 'تسجيل الخروج', 'nav.notifications': 'الإشعارات',

    'auth.title': 'تسجيل الدخول',
    'auth.subtitle': 'استخدم رقم الموبايل الذي سجّلت به في التطبيق.',
    'auth.phone': 'رقم الموبايل', 'auth.phonePlaceholder': '+963 9XX XXX XXX',
    'auth.password': 'كلمة المرور', 'auth.submit': 'تسجيل الدخول',
    'auth.required': 'يرجى إدخال رقم الموبايل وكلمة المرور.',
    'auth.unknownRole': 'لا يمكن لهذا الحساب فتح لوحة التحكم.',
    'auth.noAccountHint': 'ليس لديك حساب؟ أنشئ حسابًا من تطبيق الموبايل أولًا.',

    'common.language': 'اللغة', 'common.theme': 'الوضع الفاتح / الداكن', 'common.menu': 'القائمة', 'common.collapseMenu': 'طي / توسيع القائمة',
    'common.actions': 'الإجراءات', 'common.name': 'الاسم', 'common.phone': 'الهاتف', 'common.status': 'الحالة',
    'common.save': 'حفظ', 'common.cancel': 'إلغاء', 'common.edit': 'تعديل', 'common.remove': 'حذف',
    'common.back': 'رجوع', 'common.viewAll': 'عرض الكل', 'common.loading': 'جارٍ التحميل...',
    'common.noData': 'لا توجد بيانات لعرضها بعد.',
    'common.allCategories': 'كل التصنيفات', 'common.allStatuses': 'كل الحالات',
    'common.active': 'مفعّل', 'common.inactive': 'غير مفعّل',
    'common.activate': 'تفعيل', 'common.deactivate': 'إيقاف',
    'common.daysLeft': 'متبقي {n} يوم', 'common.overdue': 'متأخر {n} يوم',
    'form.required': 'يرجى تعبئة جميع الحقول المطلوبة.',

    'toast.apiMissing': 'لم يتم تعيين رابط الـ API بعد: {key}',
    'toast.error': 'حدث خطأ ما. حاول مرة أخرى.',
    'toast.network': 'خطأ في الشبكة. تحقق من اتصالك.',
    'toast.saved': 'تم الحفظ.',
    'notif.empty': 'لا توجد إشعارات.',

    'status.preparing': 'قيد التحضير', 'status.shipped': 'تم الشحن', 'status.received': 'مستلمة',
    'status.unpaid': 'غير مدفوع', 'status.paid': 'مدفوع',

    'book.name': 'اسم الكتاب', 'book.category': 'التصنيف', 'book.author': 'المؤلف',
    'book.quantity': 'الكمية', 'book.price': 'السعر', 'book.description': 'الوصف',
    'book.outOfStock': 'نفدت الكمية', 'book.available': 'متوفر {n}', 'book.favorite': 'المفضلة',
    'books.searchPlaceholder': 'ابحث باسم الكتاب أو المؤلف أو التصنيف',

    'order.borrower': 'المستعير', 'order.books': 'الكتب', 'order.location': 'الموقع',
    'order.status': 'حالة الطلب', 'order.payment': 'الدفع',
    'order.returnDate': 'موعد الإرجاع', 'order.returnBy': 'الإرجاع في',
    'order.pickReturnDate': 'اختر موعد الإرجاع لكل كتاب.',
    'order.addressPlaceholder': 'الشارع، البناء، المدينة...',
    'order.useMyLocation': 'استخدم موقعي الحالي',
    'order.geoSaved': 'تم تحديد الموقع.', 'order.geoDenied': 'تم رفض إذن الموقع.',
    'order.geoUnsupported': 'المتصفح لا يدعم تحديد الموقع.',
    'order.locationRequired': 'يرجى إدخال العنوان أو مشاركة موقعك.',
    'order.payMethod': 'طريقة الدفع', 'order.payCash': 'نقدًا', 'order.payTransfer': 'حوالة مصرفية', 'order.payCard': 'بطاقة',
    'order.payDetails': 'تفاصيل الدفع', 'order.payDetailsPlaceholder': 'رقم مرجعي، ملاحظات...',

    'reports.from': 'من', 'reports.to': 'إلى', 'reports.apply': 'تطبيق',
    'reports.borrowedTitle': 'الكتب المستعارة', 'reports.ordersTitle': 'الطلبات',
    'reports.subOwner': 'الكتب المستعارة والطلبات في التطبيق كله.',
    'reports.subUser': 'كتبك المستعارة وطلباتك.',

    'users.search': 'ابحث بالاسم أو رقم الهاتف', 'users.joined': 'تاريخ الانضمام',

    'owner.dashTitle': 'لوحة التحكم', 'owner.dashSub': 'أدر الكتب والطلبات والمستخدمين والتقارير من مكان واحد.',
    'owner.statUsers': 'المستعيرون', 'owner.recentOrders': 'أحدث الطلبات', 'owner.statBooks': 'الكتب', 'owner.statPending': 'طلبات قيد الانتظار', 'owner.statLoans': 'إعارات حالية', 'owner.statUnpaid': 'طلبات غير مدفوعة',
    'owner.booksSub': 'ابحث في كل الكتب وراجعها وعدّلها.',
    'owner.editBook': 'تعديل الكتاب',
    'owner.ordersSub': 'حدّث حالة التوصيل وحالة الدفع لكل طلب.',
    'owner.stockNote': 'عند تغيير حالة الطلب إلى «تم الشحن» تُخفَّض كميات كتبه تلقائيًا.',

    'user.browseTitle': 'اعثر على كتابك التالي', 'user.browseSub': 'تصفّح المكتبة حسب التصنيف أو ابحث بالاسم.',
    'user.bookDetails': 'تفاصيل الكتاب', 'user.addToOrder': 'أضف إلى طلبي', 'user.addedToOrder': 'تمت الإضافة إلى طلبك.',
    'user.addFavorite': 'إضافة إلى المفضلة', 'user.removeFavorite': 'إزالة من المفضلة',
    'user.newOrderSub': 'راجع كتبك وحدّد مواعيد الإرجاع وأرسل الطلب للموافقة عليه.',
    'user.orderBooks': 'كتب هذا الطلب', 'user.deliveryPayment': 'التوصيل والدفع',
    'user.cartEmpty': 'طلبك فارغ. أضف كتبًا أولًا.', 'user.sendOrder': 'إرسال الطلب',
    'user.orderSent': 'تم إرسال الطلب للموافقة.',
    'user.ordersSub': 'تابع طلباتك واعرف كم يومًا بقي لإرجاع كل كتاب.',
    'user.favoritesSub': 'الكتب التي حفظتها لوقت لاحق.', 'user.noFavorites': 'لا توجد كتب مفضلة بعد.'
  }
};
