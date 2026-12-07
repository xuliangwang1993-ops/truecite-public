// Copy reused verbatim from the live site (truecite.com.au, as served on
// 7 December 2026). Do not add claims here that the live service does not
// make.

import '../widgets/common.dart';

class Outcome {
  const Outcome(this.name, this.tone, this.body);
  final String name;
  final Tone tone;
  final String body;
}

class Pillar {
  const Pillar(this.index, this.eyebrow, this.title, this.body);
  final String index;
  final String eyebrow;
  final String title;
  final String body;
}

class Entry {
  const Entry(this.name, this.body);
  final String name;
  final String body;
}

class Plan {
  const Plan({
    required this.eyebrow,
    required this.name,
    required this.price,
    required this.unit,
    required this.allowance,
    required this.points,
    this.featured = false,
  });
  final String eyebrow;
  final String name;
  final String price;
  final String unit;
  final String allowance;
  final List<String> points;
  final bool featured;
}

class Faq {
  const Faq(this.q, this.a);
  final String q;
  final String a;
}

abstract final class Copy {
  // ── Masthead ────────────────────────────────────────────────────────────
  static const mastheadTag = "Citation verification · Courts of Australia";

  // ── Home: hero ──────────────────────────────────────────────────────────
  static const heroEyebrow =
      "For solicitors and counsel who file — and the systems they file from";
  static const heroTitle =
      "Check the identity behind a citation. Keep the source evidence.";
  static const heroLede =
      "Check any citation. Each one is checked live against official and dated sources: official lookups where available, official-site search across the supported jurisdictions, and the court listings and publisher records TrueCite holds. Every finding shows its evidence, its date and its limits. No language model decides the result. Your supplied materials cannot turn an unresolved authority into a verified one.";
  static const heroAside =
      "A finding should lead back to its source, its date and its limits.";
  static const liveScope =
      "Live service · scope shown with every result";
  static const liveScopeBody =
      "Every finding names its evidence and the date it was observed. Anything that cannot be confirmed comes back unresolved, never guessed. Unresolved is not a finding that the judgment does not exist.";

  // ── Three outcomes ──────────────────────────────────────────────────────
  static const outcomesTitle = "Three clear outcomes";
  static const outcomesNote =
      "Australian citation identity pilot · official and publisher evidence kept distinct";
  static const outcomes = <Outcome>[
    Outcome("Verified", Tone.pass,
        "A unique identity matches a record. The finding states whether the evidence is an official court listing or a publisher record, and the date it was observed."),
    Outcome("Identity conflict", Tone.fail,
        "The citation and the case name do not belong together. Where the case is held, the correct citation is shown."),
    Outcome("Unresolved", Tone.pending,
        "No source confirmed the citation, or it is outside coverage. Confirm the authority at its source."),
  ];

  // ── Pillars ─────────────────────────────────────────────────────────────
  static const pillars = <Pillar>[
    Pillar("01", "privacy by construction", "Your document stays in this browser.",
        "Documents are read in your browser and are not uploaded. Only the citations and case names you check are sent to our server to be checked, with an optional document fingerprint (a hash) and label, and a record of each check is kept. Judgment text is not held."),
    Pillar("02", "deterministic, logged",
        "One identity check, in the browser flow and partner API.",
        "The browser extracts citation identifiers for you to review. The server checks each submitted citation live, case name first, against official and dated sources, and stores the resulting run. Partner API requests use the same core, with scoped credentials, rate limits and safe request replay. No judgment text is held."),
    Pillar("03", "recomputable",
        "An identity report with traceable evidence.",
        "The report identifies the source observation, index and rules behind each finding. Its hash binds the stored payload. Quotations, propositions and good-law status remain unchecked."),
  ];

  // ── Your data ───────────────────────────────────────────────────────────
  static const dataTitle = "Your data, and nothing more.";
  static const dataBody1 =
      "TrueCite only receives the citation details you choose to send it. It has no access to your email, files, calendar, chats or accounts. Our AI connector for Claude and ChatGPT cannot reach them either: it sees only what your assistant puts into a TrueCite tool call.";
  static const dataBody2 =
      "Documents are read in your browser. We receive the citations you submit, an optional case name, a fingerprint and a label, and store each check on our servers in Singapore. A citation our own indexes cannot answer may be sent, with any case name you gave, to a web search provider. TrueCite runs no AI model and trains nothing on your data.";

  // ── In a firm ───────────────────────────────────────────────────────────
  static const firmTitle = "How it sits in a firm";
  static const firmModes = <Entry>[
    Entry("In the browser", "For a single submission."),
    Entry("In a partner API", "For the same check with scoped credentials."),
    Entry("At the source page (pilot)",
        "Clip, a browser extension, checks the citation on the judgment page you have open and records the page and the time."),
  ];

  static const shieldTitle = "Shield, and sword.";
  static const shieldBody1 =
      "Use the same identity check for either side’s submission. A missing record is a reason to confirm the authority at its source, not a finding that the judgment does not exist.";
  static const shieldBody2 =
      "An identity report records the findings and their limits so the practitioner can decide what further source checking is required.";
  static const shieldFoot =
      "review the findings first · retain a report of the check and its limits";

  // ── Evidence ────────────────────────────────────────────────────────────
  static const evidenceTitle = "Evidence you can inspect.";
  static const evidenceBody =
      "A citation checker should distinguish a supported identity, an identity conflict and a record it cannot resolve. TrueCite reports the source and coverage behind that distinction.";
  static const evidenceRows = <(String, String, Tone)>[
    ("Official source observation", "Dated and traceable", Tone.pass),
    ("Historical publisher record", "Clearly qualified", Tone.pending),
    ("Missing or incomplete evidence", "Left unresolved", Tone.fail),
  ];

  // ── Why ─────────────────────────────────────────────────────────────────
  static const whyTitle = "Why this exists";
  static const why = <String>[
    "The authority of the law rests on judges deciding by authorities that exist. A fabricated case in a court file misleads the court and disturbs the proper hearing of a matter. That cannot be allowed.",
    "The practitioner who never meant it is still the one who answers for it: in costs, in reputation, sometimes in the right to practise. This exists so that the first does not happen, and the second need not.",
    "And so that the profession can use these tools without fear, and keep pace.",
  ];

  // ── Method ──────────────────────────────────────────────────────────────
  static const methodTitle = "How it verifies, and what it will never claim.";
  static const methodLede =
      "A statement of method, in the form a court would expect from an expert: what was done, from which source, and where the judgment was left to a person.";
  static const steps = <Entry>[
    Entry("Parse", "Locate citation identifiers in the browser and review the list."),
    Entry("Anchor",
        "Submit the citation, with the case name when you have it. The case name is matched first."),
    Entry("Compare",
        "The citation is cross-checked against official and dated sources. A mismatch is shown with the correct citation; anything unconfirmed is left unresolved."),
    Entry("Record",
        "Issue a record of compact citation inputs, outcomes and limits; its hash identifies the record but does not itself reproduce source evidence."),
  ];
  static const proofTitle = "Proof, not promise.";
  static const proofBody =
      "A missing record never establishes fabrication. Incomplete input, conflicting evidence and unavailable coverage cannot produce a verified finding.";
  static const leavesTitle = "What it leaves to you, in writing.";
  static const leavesBody =
      "Whether an authority supports the proposition. Whether it is still good law. Whether a reported citation with no neutral form is the case you meant. Each is marked on the certificate as left to the practitioner, never silently passed.";

  static const methodPageLede =
      "TrueCite checks the citations in your work against official sources, and keeps your clients' confidential information out of it. This page says what that means for you.";
  static const safeTitle = "Safe: we do not take your confidential information";
  static const safe = <Entry>[
    Entry("Your document stays in your browser.",
        "Documents are read on your own device. Only the citations and case names you review and submit are sent to us, never the document."),
    Entry("No AI model, no training.",
        "TrueCite runs no AI model, sends nothing to AI model providers, and uses nothing you send to train anything."),
    Entry("Request contents are not logged.",
        "Our code does not write citations, case names or other request contents to logs."),
    Entry("Stored until you ask us to delete it.",
        "A record of each check is kept on our servers in Singapore until you ask us to delete it."),
    Entry("Search, only when needed.",
        "When an official lookup has no record, the citation and any case name you gave may be sent to a search provider to find candidate records. Nothing else from your document goes with it."),
  ];
  static const effectiveTitle =
      "Effective: checked live, confirmed only against a record";
  static const effectiveBody =
      "Every citation is checked live against official, dated sources at the moment you submit it, so you can correct it before you file. Fixed rules decide each result. No language model is involved, and nothing is guessed. Each result names its source and date.";
  static const outcomeTable = <Outcome>[
    Outcome("Verified", Tone.pass,
        "The citation is confirmed against a record from an official or dated source, named with its date."),
    Outcome("Conflict", Tone.fail,
        "The citation and the case name do not belong together. The correct citation is shown so that you can fix it."),
    Outcome("Unresolved", Tone.pending,
        "We could not confirm the citation, and the result says why. It is not a finding that the judgment does not exist; confirm it at its source."),
  ];
  static const coverageNote =
      "Nothing is confirmed without a record. Coverage: Australia and the United Kingdom, plus other common-law jurisdictions on a best-effort basis.";
  static const courtsTitle = "What the courts require";
  static const courtsBody =
      "Australian courts, including the Federal Court (Practice Note GPN-AI) and the Supreme Court of New South Wales (SC Gen 23), expect practitioners to confirm that the authorities they cite exist, and not to rely on a generative AI tool alone to do it. Practitioners remain responsible for every citation they put before a court. TrueCite supports that duty with an independent, dated record of each check.";
  static const courtsLimit =
      "TrueCite does not read the authority for you. Whether it supports the proposition, and whether it is still good law, remains for the practitioner.";
  static const attributionTitle = "Attribution and licences";
  static const attribution =
      "Sources: High Court of Australia; Federal Court of Australia; NSW Caselaw; Supreme Court of Victoria; Isaacus / Open Australian Legal Corpus, CC BY 4.0. Metadata is normalised for citation lookup. These are unofficial source records, and no court affiliation or endorsement is implied.";
  static const attributionUk =
      "United Kingdom results: Contains information licensed under the Open Justice - Licence v2.0.";

  // ── Pricing ─────────────────────────────────────────────────────────────
  static const promo =
      "Black Friday — A\$2 per search, until 31 December. No code needed.";
  static const promoNote =
      "A\$2 is the per-report price during the promotion. Multi-check packs and monthly plans below are priced separately.";
  static const pricingTitle =
      "Not AI. Checks whether your AI-drafted citations exist.";
  static const pricingLede =
      "All prices below are in Australian dollars and include GST. Reports are included with checks, not sold twice.";
  static const trial =
      "Start with 25 checks free. One trial per eligible new account, valid for 14 days. No card required. Existing free-report entitlements are not converted into check credits.";
  static const plans = <Plan>[
    Plan(
      eyebrow: "Occasional use",
      name: "Pay as you go",
      price: "A\$9.90",
      unit: "per 25-check pack",
      allowance: "25 citation checks",
      points: [
        "One user. Purchased credits do not expire.",
        "Use them on the website or supported connector once account billing is enabled.",
        "Results, source information and reports included.",
      ],
    ),
    Plan(
      eyebrow: "For individual practitioners",
      name: "Solo",
      price: "A\$49.95",
      unit: "for 300 checks",
      allowance: "300 citation checks",
      points: [
        "One independent user. One-off prepaid pack; credits do not expire.",
        "Optional A\$19 top-up for 100 checks.",
        "Results, source information and reports included.",
      ],
      featured: true,
    ),
    Plan(
      eyebrow: "For small practices",
      name: "Firm",
      price: "A\$149.95",
      unit: "for 1,200 checks",
      allowance: "1,200 citation checks",
      points: [
        "Up to five independent users with shared credits and one bill.",
        "Available after team access is enabled. Optional A\$15 top-up for 100 checks.",
        "Results, source information and reports included.",
      ],
    ),
  ];
  static const plansNote =
      "Monthly credits expire at the end of the paid period. Purchased one-off and top-up credits do not expire. Automatic top-ups are off; checks pause when there are insufficient credits. No annual plans are on sale.";
  static const apiTitle = "Developer API";
  static const apiLede =
      "Three ways to buy production access to the citation-check API. Prices are in Australian dollars and include GST for Australian companies. UK companies pay sterling prices (see truecite.uk); other overseas businesses pay the price less GST (GST-free export).";
  static const apiTiers = <(String, String)>[
    ("Pay as you go", "A\$0.10 per check, billed monthly in arrears, with a monthly cap."),
    ("Monthly 4,000", "A\$300 per month, including 4,000 checks."),
    ("Monthly 30,000", "A\$800 per month, including 30,000 checks."),
  ];
  static const apiNote =
      "No overage: when a plan’s checks run out, API requests stop (HTTP 429) until the next month or an upgrade. Free sandbox keys include 100 checks a month. Production keys require business verification (ABN for Australian companies), acceptance of the API agreement and a card on file.";
  static const faqs = <Faq>[
    Faq("What counts as one check?",
        "One distinct citation identity and its asserted case name. Repeated copies of the same named citation in one batch share a check; all occurrences remain traceable. The same citation number with different asserted names is checked separately."),
    Faq("Do unresolved results use a credit?",
        "A supported check that completes normally can use a credit even when its result remains unresolved. An unresolved result does not mean the case does not exist. Unsupported input, unreadable files and checks not completed because of service or required-source failure do not use credits."),
    Faq("Will retries or reports cost extra?",
        "No. Replaying an existing run, reopening its result or downloading its report does not use another credit. An explicitly requested new check can use new credits. A failed check releases its reserved credits."),
    Faq("What happens to my current allowance?",
        "Existing free reports remain free reports, not citation credits. Existing purchases, confirmed orders, report links and historical hashes are preserved. No retrospective charges and no automatic conversion of existing partner agreements."),
    Faq("What does the service not check?",
        "Coverage is partial and disclosed with the results. Quotation text, paragraph content, legal propositions and good-law status are not checked. A source-backed identity finding is not a guarantee that a submission is legally correct or court-approved."),
  ];

  // ── Home pricing teaser ─────────────────────────────────────────────────
  static const pricedTitle = "Priced so that no one has to think about it.";
  static const homeTiers = <Plan>[
    Plan(
      eyebrow: "Single report · account required",
      name: "Check, review, then issue.",
      price: "A\$2.00",
      unit: "per certificate, includes GST",
      allowance: "",
      points: [
        "Review the findings first. Citation checks do not charge your card.",
        "Pay by card on Revolut's hosted checkout page. The report issues automatically once the payment is confirmed.",
        "Create your verification run before making a payment.",
      ],
    ),
    Plan(
      eyebrow: "Member · firm or counsel",
      name: "Register your firm. Ten certificates on us.",
      price: "A\$2.00",
      unit: "per report after the free allowance, includes GST",
      allowance: "",
      points: [
        "First ten free. One firm, one ABN, one trial.",
        "Your account keeps its reports and remaining free allowance.",
        "Sign in by a code sent to your firm email. No password to keep.",
      ],
      featured: true,
    ),
    Plan(
      eyebrow: "Practice · chambers and firms",
      name: "Connect your legal platform.",
      price: "By agreement",
      unit: "partner pilots",
      allowance: "",
      points: [
        "Volume and commercial rates agreed before billing.",
        "Scoped partner credentials and separate sandbox usage.",
        "Results-only API and a live integration demonstration.",
      ],
    ),
  ];
  static const membershipTitle = "Membership is by firm, and takes a minute.";
  static const membershipBody =
      "Your ABN identifies the firm; your firm email identifies you. We send a code, you sign in. There is no password to keep. Submission and judgment text stay in your browser; an issued certificate retains compact result rows, a document label and fingerprints, server-held source provenance, and the firm or payment reference.";
  static const membershipCounsel =
      "Counsel register in their own name with their own ABN. The ten free certificates belong to the firm, not the person, so a trial is used once.";

  // ── Try ─────────────────────────────────────────────────────────────────
  static const tryEyebrow = "For a single citation · no account";
  static const tryTitle = "Try one citation. No account.";
  static const tryLede =
      "Enter a citation identity. The same engine as the signed-in check runs. The run is limited, logged as a demonstration, and does not issue a retained firm certificate.";
  static const tryLimit =
      "Unresolved is not a finding that the judgment does not exist. TrueCite attests existence only and does not supply the judgment text.";
  static const tryScope =
      "TrueCite checks citation identity against its stated source snapshots and declared external evidence. Quotation accuracy, propositions and good-law status remain unchecked. The practitioner remains responsible.";
  static const tryGuest =
      "Guest runs are demonstration runs. A retained firm certificate is issued from the signed-in flow only.";

  // ── Security ────────────────────────────────────────────────────────────
  static const securityLede =
      "What TrueCite can see, what it keeps, and who else sees anything.";
  static const securityIntro =
      "TrueCite only receives the citation details you choose to send it. It has no access to your email, files, calendar, chats or accounts, and nothing in TrueCite (including the AI connector) is able to reach them.";
  static const shortVersion = <String>[
    "Documents you check on this website are read in your browser. We receive the citations you review and submit, not the document.",
    "We receive citations, an optional case name, an optional document fingerprint (a hash) and a label. For the ABN tool, an ABN and an optional name.",
    "Our AI connector for Claude, ChatGPT and other MCP clients sees only what your AI assistant puts into a TrueCite tool call. It has no tool for opening files, reading mail or browsing your conversation.",
    "We store each check on our servers in Singapore. Your records are kept until you ask us to delete them.",
    "If our own indexes cannot answer a citation, that citation and any case name you gave may be sent to a web search provider. Nothing else from your document goes with it.",
    "We use no AI model to make findings, send nothing to AI model providers, and train nothing on your data.",
  ];
  static const receive = <Entry>[
    Entry("Try page (no account)",
        "One citation and, if you type one, a case name."),
    Entry("Signed-in document check",
        "Your .docx, .pdf or .txt file is opened in your browser. We receive the list of citations you review and submit (up to 100), a SHA-256 fingerprint of the extracted text, and a report label. The document text itself is not sent."),
    Entry("Partner API (/api/v2)",
        "The same fields: citation items, an optional fingerprint and an optional label. Any other field is refused with an error. Each citation is limited to 2,048 bytes."),
    Entry("AI connector (Claude, ChatGPT)",
        "The arguments of the tool your assistant calls, and nothing else."),
    Entry("Your account",
        "Firm name, ABN, contact name and email address. Sign-in uses emailed one-time codes; we store only a hash of each code, and there is no password."),
    Entry("Payments",
        "Card details are entered on Revolut's hosted page and never reach us. We keep the Revolut order number and payment status."),
  ];
  static const never = <String>[
    "The text of a document you check on this website, including quotations and submissions.",
    "Your email, files, calendar, contacts, chat history or AI conversations.",
    "Card numbers or passwords.",
  ];
  static const honestLimit =
      "One honest limit: a citation field is free text of up to 2,048 bytes. Whatever is typed or pasted into it, or whatever an AI assistant puts into it, is received and stored like any citation. Put only citations and case names there.";

  // ── Footer ──────────────────────────────────────────────────────────────
  static const footerDisclaimer =
      "TrueCite cross-verifies citation identity against official and dated sources, and says so when it cannot. Quotation accuracy, propositions and good-law status remain unchecked. The practitioner remains responsible.";
  static const patent =
      "Australian provisional patent application no. 2026907583 · filed 6 September 2026. A filing is not a grant.";
  static const entity =
      "TrueCite · Sydney · Ronglai Zhang trading as TrueCite · ABN 89 164 684 543";
}
