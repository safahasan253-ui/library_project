<?php

namespace App\Notifications;

use App\Models\OrderItem;
use Illuminate\Bus\Queueable;
use Illuminate\Notifications\Notification;

class ReturnReminderNotification extends Notification
{
    use Queueable;

    protected $orderItem;

    public function __construct(OrderItem $orderItem)
    {
        $this->orderItem = $orderItem;
    }

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(object $notifiable): array
    {
        return [
            'title' => 'Return Reminder',
            'message' => 'Your book return date is approaching.',
            'book_name' => $this->orderItem->book->name,
            'return_date' => $this->orderItem->return_date->format('Y-m-d'),
            'order_item_id' => $this->orderItem->id,
        ];
    }
}
