<?php

namespace App\Http\Controllers;
use App\Models\User;
use App\Models\Order;
use App\Models\Book;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use App\Notifications\NewOrderNotification;
use App\Models\OrderItem;
class OrderController extends Controller
{

public function store(Request $request)
{
    $validated = $request->validate([
        'location' => 'required|string',
        'payment_method' => 'required|string',
        'payment_reference' => 'nullable|string',

        'items' => 'required|array|min:1',
        'items.*.book_id' => 'required|exists:books,id',
        'items.*.quantity' => 'required|integer|min:1',
        'items.*.return_date' => 'required|date|after:today',
    ]);

    return DB::transaction(function () use ($validated, $request) {

        $requestedQuantities = [];

foreach ($validated['items'] as $item) {
    $bookId = $item['book_id'];

    if (!isset($requestedQuantities[$bookId])) {
        $requestedQuantities[$bookId] = 0;
    }

    $requestedQuantities[$bookId] += $item['quantity'];
}

foreach ($requestedQuantities as $bookId => $quantity) {

    $book = Book::where('id', $bookId)
        ->lockForUpdate()
        ->firstOrFail();

    if ($book->quantity < $quantity) {
        throw \Illuminate\Validation\ValidationException::withMessages([
            'quantity' => 'الكمية المطلوبة غير متوفرة للكتاب: ' . $book->name,
        ]);
    }
}
        $order = Order::create([
            'user_id' => $request->user()->id,
            'location' => $validated['location'],
            'payment_method' => $validated['payment_method'],
            'payment_reference' => $validated['payment_reference'] ?? null,
        ]);

        foreach ($validated['items'] as $item) {
            $order->items()->create($item);
        }

        // Send notification to library owners
      DB::afterCommit(function () use ($order) {

    $owners = User::where('role', 'owner')->get();

    foreach ($owners as $owner) {
        $owner->notify(new NewOrderNotification($order));
    }

});
    });
}


public function myOrders(Request $request)
{
    $orders = Order::where('user_id', $request->user()->id)
        ->with('items.book')
        ->latest()
        ->get();

    return response()->json([
        'orders' => $orders
    ]);
}

public function allOrders()
{
    $orders = Order::with(['user', 'items.book'])
        ->latest()
        ->get();

    return response()->json([
        'orders' => $orders
    ]);
}

public function updateStatus(Request $request, $id)
{
    $validated = $request->validate([
        'status' => 'required|in:shipped,received',
    ]);

    return DB::transaction(function () use ($validated, $id) {

        $order = Order::with('items.book')
            ->lockForUpdate()
            ->findOrFail($id);

        if ($order->status === 'preparing' && $validated['status'] === 'shipped') {

            foreach ($order->items as $item) {
                $book = Book::where('id', $item->book_id)
                    ->lockForUpdate()
                    ->firstOrFail();

                if ($book->quantity < $item->quantity) {
                    throw \Illuminate\Validation\ValidationException::withMessages([
                        'quantity' => 'الكمية غير كافية للكتاب: ' . $book->name,
                    ]);
                }

                $book->decrement('quantity', $item->quantity);
            }

        } elseif (
            $order->status !== 'shipped' ||
            $validated['status'] !== 'received'
        ) {
            return response()->json([
                'message' => 'تغيير حالة الطلب غير مسموح'
            ], 422);
        }

        $order->update([
            'status' => $validated['status']
        ]);

        return response()->json([
            'message' => 'تم تحديث حالة الطلب بنجاح',
            'order' => $order->fresh('items.book')
        ]);
    });
}

public function updatePaymentStatus(Request $request, $id)
{
    $validated = $request->validate([
        'payment_status' => 'required|in:paid',
    ]);

    $order = Order::findOrFail($id);

    $order->update([
        'payment_status' => $validated['payment_status']
    ]);

    return response()->json([
        'message' => 'تم تحديث حالة الدفع بنجاح',
        'order' => $order
    ]);
}

public function returnBook($id)
{
    return DB::transaction(function () use ($id) {

        $item = OrderItem::where('id', $id)
            ->lockForUpdate()
            ->firstOrFail();

        $order = Order::where('id', $item->order_id)
            ->lockForUpdate()
            ->firstOrFail();

        // The order must be received first
        if ($order->status !== 'received') {
            return response()->json([
                'message' => 'لا يمكن إرجاع الكتاب قبل استلام الطلب'
            ], 422);
        }

        // Prevent returning the same item twice
        if ($item->returned_at !== null) {
            return response()->json([
                'message' => 'تم إرجاع هذا الكتاب مسبقاً'
            ], 422);
        }

        $book = Book::where('id', $item->book_id)
            ->lockForUpdate()
            ->firstOrFail();

        // Restore the book quantity
        $book->increment('quantity', $item->quantity);

        // Record return date and time
        $item->update([
            'returned_at' => now()
        ]);

        return response()->json([
            'message' => 'تم تأكيد إرجاع الكتاب بنجاح',
            'item' => $item->fresh('book'),
            'book_quantity' => $book->fresh()->quantity
        ]);
    });
}

public function reports(Request $request)
{
    $validated = $request->validate([
        'from' => 'required|date',
        'to' => 'required|date|after_or_equal:from',
    ]);

    $from = $validated['from'];
    $to = $validated['to'];
$ordersCount = Order::whereDate('created_at', '>=', $from)
    ->whereDate('created_at', '<=', $to)
    ->count();
    $borrowedBooksCount = DB::table('order_items')
        ->join('orders', 'orders.id', '=', 'order_items.order_id')
        ->whereIn('orders.status', ['shipped', 'received'])
       ->whereDate('orders.created_at', '>=', $from)
->whereDate('orders.created_at', '<=', $to)
        ->sum('order_items.quantity');

    return response()->json([
        'orders_count' => $ordersCount,
        'borrowed_books_count' => $borrowedBooksCount,
        'period' => [
            'from' => $from,
            'to' => $to
        ]
    ]);
}
public function myNotifications(Request $request)
{
    $notifications = $request->user()
        ->notifications()
        ->latest()
        ->get();

    return response()->json([
        'notifications' => $notifications
    ]);
}

public function markNotificationAsRead(Request $request, $id)
{
    $notification = $request->user()
        ->notifications()
        ->where('id', $id)
        ->firstOrFail();

    $notification->markAsRead();

    return response()->json([
        'message' => 'تم تحديد الإشعار كمقروء'
    ]);
}

}
