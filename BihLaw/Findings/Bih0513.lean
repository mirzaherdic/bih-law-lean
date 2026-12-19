import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0513: a debtor pays the whole debt, the naknadni teret prinude, the interest and the costs thirty minutes before the direct sale of his seized goods opens: the pre-sale actions stop, as the payment comes before the opening (Zakon o postupku prinudne naplate indirektnih poreza čl. 16 st. 5) vs the debtor may pay only until one hour before the sale, so the sale may go ahead (Pravilnik o provođenju postupka prinudne naplate indirektnih poreza čl. 38 st. 3, a contrario)

Zakon o postupku prinudne naplate indirektnih poreza (Službeni glasnik BiH 89/05, 62/11; the Parliamentary Assembly's
unofficial consolidated text of October 2016 in `corpus/`; no amending act after 62/11) and the Director's Pravilnik o
provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20; no amendment), adopted with the
Governing Board's consent under čl. 23 st. 3 of the law ('UIO je ovlašten da donosi propise za daljnje provođenje
prinudne naplate indirektnih poreza', preamble). Formalized in MH-610.

Dates. Both texts are in the form the corpus holds since 2020: the law was last amended by 62/11 (whichever of 89/05
and 62/11 wrote čl. 16 st. 5, its wording has stood since 2011), and the rulebook 35/20 was never amended. The witness is
in 2026.

The texts, read whole.
* Law čl. 16 st. 1: 'Prodaja imovine vrši se putem aukcije, licitacije ili direktne prodaje u slučajevima i pod
  uslovima koji će biti propisani podzakonskim aktima …'. St. 5: 'Upravne radnje koje prethode prodaji imovine mogu se
  obustaviti u svakom momentu do otvaranja licitacije, tendera ili direktne prodaje, plaćanjem duga po osnovu indirektnog
  poreza, naknadnog tereta prinude, zateznih kamata i troškova postupka.' Čl. 17 st. 1 tač. a: the procedure ends by
  payment of the debt, interest, naknadni teret prinude and costs. Čl. 9 st. 1 tač. b: it is stopped for good ex officio
  if the debtor proves the debt paid.
* Rulebook čl. 38 ('Nalog za prinudnu naplatu') st. 2: voluntary payment within ten days of service of the order. St. 3:
  'Dužnik može izmiriti dug ili dio duga u svakoj fazi postupka sve do jednog sata prije početka prodaje zaplijenjene
  imovine.' Čl. 68 st. 1: sale by public auction, public bidding (licitacija) or direct sale. Čl. 74 (direct sale): the
  sale is announced with its date and hour (st. 6 tač. b), and 'Određenog dana i u određeno vrijeme, u prisustvu svih
  učesnika, Odbor otvara koverte i prodaje imovinu licu sa najboljom ponudom' (st. 9). Čl. 70 st. 2 tač. f: the auction
  notice warns 'da se aukcija poništava ako su dug, naknadni teret prinude, troškovi pljenidbe i zatezne kamate plaćeni
  prije otvaranja aukcije'.

Readings the proof rests on.
* **What čl. 38 st. 3 says about the last hour (`Reading`).** Read as a cut-off (`Reading.cutoff`): 'može … sve do jednog
  sata prije početka prodaje' sets until when the debtor may pay in the procedure, and a contrario a payment in the last
  hour before the sale opens is not one the rulebook gives effect to, so the sale may go ahead. The paragraph speaks of
  the whole debt ('dug ili dio duga') and of 'svakoj fazi postupka', the words of a time limit on payment, not of a
  booking rule. Read only as a rule for booking payments (`Reading.bookingOnly`), with the stop of the sale governed by
  the law and by čl. 70 st. 2 tač. f, it says nothing about the effect of a payment in the last hour, and nothing collides
  (`no_collision_on_bookingOnly`). That harmonising reading has no word in čl. 38 to rest on, but it avoids the clash with
  the rulebook's own čl. 70 st. 2 tač. f. The module proves the conflict on `Reading.cutoff`; the a contrario argument is
  itself a reading.
* Law čl. 16 st. 5 is read as giving the debtor the stop: once the full sum is paid before the opening, the authority
  must not go on with the sale ('mogu se obustaviti … plaćanjem', with čl. 17 st. 1 tač. a and čl. 9 st. 1 tač. b).
* Law st. 5 names 'licitacije, tendera ili direktne prodaje', not 'aukcije', though st. 1 names auctions. The witness is
  a direct sale, which st. 5 names; for an auction the law's stop rests on čl. 9 and 17 rather than st. 5 and is not
  modelled. 'početka prodaje' of čl. 38 st. 3 and 'otvaranja … direktne prodaje' of law st. 5 are the same moment: the
  hour the committee opens the envelopes (čl. 74 st. 9).

Modelling choices.
* Time in whole minutes before the announced opening of the sale. Situation: the form of the sale; whether the debtor
  pays the whole debt, the naknadni teret prinude, the interest and the costs; how many minutes before the opening he
  pays (0 = at or after the opening). Conduct: whether the authority goes on with the sale.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0513

/-- How rulebook čl. 38 st. 3 is read. -/
inductive Reading where
  /-- A time limit on payment: a contrario, a payment in the last hour does not stop the sale. -/
  | cutoff
  /-- A rule for booking payments only; it says nothing about stopping the sale. -/
  | bookingOnly
  deriving Repr, DecidableEq

/-- The form of the sale (law čl. 16 st. 1; rulebook čl. 68 st. 1). -/
inductive SaleForm where
  | auction
  | bidding
  | direct
  deriving Repr, DecidableEq

/-- A payment by the debtor before a sale of seized property. -/
structure Payment where
  /-- The form of the sale. -/
  form : SaleForm
  /-- The debtor pays the whole debt, the naknadni teret prinude, the interest and the costs (law čl. 16 st. 5). -/
  paysInFull : Bool
  /-- Whole minutes between the payment and the announced opening of the sale (0: at or after the opening). -/
  minutesBefore : Nat
  deriving Repr

/-- What the authority does. -/
structure Action where
  /-- It goes on with the sale. -/
  proceeds : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o postupku prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 89/05, 62/11", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
    gazette := "Službeni glasnik BiH 35/20", article }

/-- Law čl. 16 st. 5: "Upravne radnje koje prethode prodaji imovine mogu se obustaviti u svakom momentu do otvaranja
licitacije, tendera ili direktne prodaje, plaćanjem duga po osnovu indirektnog poreza, naknadnog tereta prinude,
zateznih kamata i troškova postupka."

Conditions encoded: a sale by bidding or direct sale (the forms st. 5 names; a tender is not a form of rulebook čl. 68),
the full sum paid, before the opening. Compliant: the authority does not go on with the sale. -/
def stopOnPayment : Norm Payment Action :=
  { source := lawSrc "čl. 16 st. 5"
    scope := fun s => (s.form = .bidding ∨ s.form = .direct) ∧ s.paysInFull = true ∧ 0 < s.minutesBefore
    deontic := .duty fun _ a => a.proceeds = false }

/-- Rulebook čl. 38 st. 3 (a contrario): "Dužnik može izmiriti dug ili dio duga u svakoj fazi postupka sve do jednog
sata prije početka prodaje zaplijenjene imovine."

Conditions encoded: on `Reading.cutoff`, a payment made less than one hour (60 minutes) before the start of the sale.
Allowed: the authority goes on with the sale. On `Reading.bookingOnly` the paragraph governs no such case. -/
def lastHourCutoff (r : Reading) : Norm Payment Action :=
  { source := rulebookSrc "čl. 38 st. 3 (a contrario)"
    scope := fun s => r = .cutoff ∧ s.minutesBefore < 60
    deontic := .permission fun _ a => a.proceeds = true }

/-- Witness: the whole sum paid thirty minutes before a direct sale opens. -/
def witness : Payment :=
  { form := .direct, paysInFull := true, minutesBefore := 30 }

/-- For a sale by bidding or direct sale paid in full, the two collide exactly when the payment falls within the last
hour before the opening (on the cut-off reading). -/
theorem collide_iff (s : Payment) (hf : s.form = .bidding ∨ s.form = .direct) (hp : s.paysInFull = true) :
    Collide stopOnPayment (lastHourCutoff .cutoff) s ↔ 0 < s.minutesBefore ∧ s.minutesBefore < 60 := by
  constructor
  · intro ⟨⟨⟨_, _, h0⟩, _⟩, ⟨⟨_, h60⟩, _⟩, _⟩
    exact ⟨h0, h60⟩
  · intro ⟨h0, h60⟩
    exact ⟨Norm.applies_of_no_exceptions rfl ⟨hf, hp, h0⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, h60⟩,
      ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide stopOnPayment (lastHourCutoff .cutoff) witness :=
  (collide_iff witness (.inr rfl) rfl).mpr ⟨by decide, by decide⟩

/-- The witness in words: the Indirect Taxation Authority seized a debtor's stock of building materials and announced a
direct sale for 10:00 on 12 March 2026 (rulebook čl. 74 st. 6 and 9). At 09:30 the debtor pays into the single account
the whole debt, the naknadni teret prinude, the interest and the costs, and asks for the sale to be called off. Law
čl. 16 st. 5: the payment comes before the opening of the direct sale, so the pre-sale actions stop and the sale must
not go on. Rulebook čl. 38 st. 3: the debtor could pay only until 09:00, so the 09:30 payment is outside the time the
rulebook gives effect to and the committee may open the envelopes and sell. The rulebook allows what the law forbids. It
is a bylaw of the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict stopOnPayment (lastHourCutoff .cutoff) :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On `Reading.bookingOnly` nothing collides: čl. 38 st. 3 then governs no stop of the sale. -/
theorem no_collision_on_bookingOnly (s : Payment) :
    ¬ Collide stopOnPayment (lastHourCutoff .bookingOnly) s := by
  intro ⟨_, ⟨⟨hr, _⟩, _⟩, _⟩
  exact Reading.noConfusion hr

/-- Control: a payment an hour or more before the opening stops the sale under both. -/
theorem no_collision_if_paid_an_hour_ahead (r : Reading) (s : Payment) (h : 60 ≤ s.minutesBefore) :
    ¬ Collide stopOnPayment (lastHourCutoff r) s := by
  intro ⟨_, ⟨⟨_, h60⟩, _⟩, _⟩
  omega

/-- Control: a payment of part of the sum does not stop the sale under the law. -/
theorem no_collision_if_partial (r : Reading) (s : Payment) (h : s.paysInFull = false) :
    ¬ Collide stopOnPayment (lastHourCutoff r) s := by
  intro ⟨⟨⟨_, hp, _⟩, _⟩, _⟩
  rw [h] at hp
  exact Bool.noConfusion hp

/-- Control: an auction is not among the forms law čl. 16 st. 5 names (its stop rests on čl. 9 and 17, not modelled). -/
theorem no_collision_at_auction (r : Reading) (s : Payment) (h : s.form = .auction) :
    ¬ Collide stopOnPayment (lastHourCutoff r) s := by
  intro ⟨⟨⟨hf, _⟩, _⟩, _⟩
  rw [h] at hf
  rcases hf with hf | hf <;> exact SaleForm.noConfusion hf

end BihLaw.Findings.Bih0513
