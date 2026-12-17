<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use App\Models\OrderItem;
use App\Notifications\ReturnReminderNotification;

class SendReturnReminders extends Command
{
    protected $signature = 'app:send-return-reminders';

    protected $description = 'Send reminders to borrowers before book return dates';

    public function handle()
    {
        $returnDate = now()->addDays(2)->toDateString();

        $items = OrderItem::with(['order.user', 'book'])
            ->whereDate('return_date', $returnDate)
            ->whereHas('order', function ($query) {
                $query->whereIn('status', ['shipped', 'received']);
            })
            ->get();

        foreach ($items as $item) {

            $borrower = $item->order->user;

            // Check if reminder was already sent
            $alreadyNotified = $borrower->notifications()
                ->where('type', ReturnReminderNotification::class)
                ->where('data->order_item_id', $item->id)
                ->exists();

            if ($alreadyNotified) {
                continue;
            }

            // Send reminder
            $borrower->notify(
                new ReturnReminderNotification($item)
            );
        }

        $this->info('Return reminders processed successfully.');

        return Command::SUCCESS;
    }
}
