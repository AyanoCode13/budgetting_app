import Stripe from "stripe";
import type { FunctionEnv } from "./env.js";
import { ensureProfile, setStripeCustomer, updatePremiumByCustomer } from "./db.js";
import { HttpError } from "./http.js";

export function stripeClient(secret: string): Stripe {
  return new Stripe(secret);
}

function premiumUntilFromSubscription(subscription: Stripe.Subscription): Date | null {
  const end = subscription.items.data[0]?.current_period_end ?? subscription.cancel_at;
  if (!end) return null;
  return new Date(end * 1000);
}

function mapSubscriptionStatus(status: Stripe.Subscription.Status): string {
  if (status === "active") return "active";
  if (status === "trialing") return "trialing";
  if (status === "past_due" || status === "unpaid") return "past_due";
  if (status === "canceled" || status === "incomplete_expired") return "canceled";
  return "free";
}

export async function createCheckoutSession(
  stripe: Stripe,
  env: FunctionEnv,
  userId: string,
): Promise<{ url: string }> {
  const profile = await ensureProfile(userId);
  let customerId = profile.stripe_customer_id;
  if (!customerId) {
    const customer = await stripe.customers.create({
      metadata: { user_id: userId },
    });
    customerId = customer.id;
    await setStripeCustomer(userId, customerId);
  }

  const session = await stripe.checkout.sessions.create({
    mode: "subscription",
    customer: customerId,
    client_reference_id: userId,
    line_items: [{ price: env.stripePriceId, quantity: 1 }],
    success_url: env.stripeSuccessUrl,
    cancel_url: env.stripeCancelUrl,
    metadata: { user_id: userId },
    subscription_data: { metadata: { user_id: userId } },
  });
  if (!session.url) {
    throw new HttpError(502, "Stripe did not return a checkout URL", "stripe_error");
  }
  return { url: session.url };
}

export async function createPortalSession(
  stripe: Stripe,
  env: FunctionEnv,
  userId: string,
): Promise<{ url: string }> {
  const profile = await ensureProfile(userId);
  if (!profile.stripe_customer_id) {
    throw new HttpError(400, "No Stripe customer on this account", "no_customer");
  }
  const session = await stripe.billingPortal.sessions.create({
    customer: profile.stripe_customer_id,
    return_url: env.stripePortalReturnUrl,
  });
  return { url: session.url };
}

async function subscriptionFromEvent(
  stripe: Stripe,
  event: Stripe.Event,
): Promise<Stripe.Subscription | null> {
  const object = event.data.object as { object?: string; subscription?: string | Stripe.Subscription };
  if (object.object === "subscription") {
    return event.data.object as Stripe.Subscription;
  }
  const subscriptionId =
    typeof object.subscription === "string"
      ? object.subscription
      : object.subscription?.id;
  if (!subscriptionId) return null;
  return stripe.subscriptions.retrieve(subscriptionId);
}

export async function applyStripeEvent(stripe: Stripe, event: Stripe.Event): Promise<void> {
  switch (event.type) {
    case "checkout.session.completed": {
      const session = event.data.object as Stripe.Checkout.Session;
      const userId = session.client_reference_id ?? session.metadata?.user_id ?? null;
      const customerId =
        typeof session.customer === "string" ? session.customer : session.customer?.id;
      if (!customerId) return;
      const subscription = await subscriptionFromEvent(stripe, event);
      await updatePremiumByCustomer({
        customerId,
        userId,
        status: subscription ? mapSubscriptionStatus(subscription.status) : "active",
        premiumUntil: subscription ? premiumUntilFromSubscription(subscription) : null,
      });
      return;
    }
    case "customer.subscription.updated":
    case "customer.subscription.deleted":
    case "invoice.paid":
    case "invoice.payment_failed": {
      const subscription = await subscriptionFromEvent(stripe, event);
      if (!subscription) return;
      const customerId =
        typeof subscription.customer === "string"
          ? subscription.customer
          : subscription.customer.id;
      await updatePremiumByCustomer({
        customerId,
        userId: subscription.metadata?.user_id ?? null,
        status:
          event.type === "customer.subscription.deleted"
            ? "canceled"
            : mapSubscriptionStatus(subscription.status),
        premiumUntil: premiumUntilFromSubscription(subscription),
      });
      return;
    }
    default:
      return;
  }
}

export function constructStripeEvent(
  stripe: Stripe,
  rawBody: string,
  signature: string | null,
  webhookSecret: string,
): Stripe.Event {
  if (!signature) {
    throw new HttpError(400, "Missing Stripe signature", "invalid_signature");
  }
  try {
    return stripe.webhooks.constructEvent(rawBody, signature, webhookSecret);
  } catch {
    throw new HttpError(400, "Invalid Stripe signature", "invalid_signature");
  }
}
