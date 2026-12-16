# Guitar lessons — Acuity and Stripe discussion

This export condenses the scheduling and payment portion of the conversation.

**Scott:** I want a way to schedule and collect money without overbooking. I want a buffer between lessons.

**Codex:** Start with an inquiry form, a cap of four active students, and a 15-minute break after each lesson. Acuity can enforce appointment limits and add padding. Connect a payment processor if you want to take payments through Acuity. Keep track of active students separately from appointment limits.

**Scott:** I like prepaid lessons and the student limit. I’d like to sell individual lessons, with a discounted four-lesson package as an option.

**Codex:** Keep the existing individual prices and offer 10% off four lessons:

| Lesson length | Single lesson | Four lessons | Savings |
|---|---:|---:|---:|
| 30 minutes | $30 | $108 | $12 |
| 60 minutes | $50 | $180 | $20 |

Agree on one date for an individual lesson or all four dates for a package before collecting payment. Reserve 45 minutes for a 30-minute lesson and 75 minutes for a 60-minute lesson to protect the break. Use a waitlist when the roster is full.

**Scott:** Now I need help setting up the scheduling and payment we decided on.

**Codex:** For the initial four-student launch, use the existing “Ask about lessons” form, a private calendar, and one Stripe invoice per booking:

1. Check capacity and agree on dates. Count pending holds toward the four-student cap.
2. Hold the dates on your calendar, including the buffer.
3. Send a Stripe invoice covering the single lesson or the package. Include dates, time zone, and a payment deadline.
4. Confirm the booking and send the Zoom details after payment. If the deadline passes without payment, void the unpaid invoice and release the holds.

**Scott:** So I need to sign up for Acuity and Stripe individually?

**Codex:** Yes, if you want students to book and pay through Acuity. Acuity handles scheduling, and Stripe handles payments. Reuse an existing Stripe account or create one, then connect it in Acuity under **Payments → Stripe → Connect**. Acuity also supports Square and PayPal.

For the manual workflow above, a Stripe account and your existing calendar are enough. Acuity is optional and can be added later for automatic scheduling and buffers.

## References

- [Connect a payment processor to Acuity](https://help.acuityscheduling.com/hc/en-us/articles/28050756621325-Connecting-and-disconnecting-payment-processors)
- [Add padding between Acuity appointments](https://help.acuityscheduling.com/hc/en-us/articles/16676926857101-Adding-padding-between-appointments)
- [Set up Acuity packages](https://help.acuityscheduling.com/hc/en-us/articles/16676883484813-Set-up-edit-and-delete-packages)
- [Create and send Stripe invoices](https://docs.stripe.com/invoicing/dashboard)
