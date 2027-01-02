import BihLaw.Defeasible

/-!
# BIH-4252: a misdemeanour order sent by post in Kanton Sarajevo, delivered after five working days (decree on the Register čl. 31 st. 3) vs when it is handed over (FBiH Zakon o prekršajima čl. 18 st. 2 with Zakon o krivičnom postupku čl. 184, 186)

Formalized in MH-3687.

**The decree** (25/19, 19/22; in force 28. 6. 2019) čl. 31.
* st. 1: the order may be delivered in person or by post. St. 2: 'Kada je prekršajni nalog uručen lično, datum uručenja je datum kada ga je okrivljeni primio.'
* st. 3: 'Kada je prekršajni nalog uručen putem pošte, smatrat će se da je dostavljanje izvršeno po isteku pet radnih dana nakon što ga je Ured predao na poštu.'

**The federal laws.**
* Zakon o prekršajima (ZP) čl. 18 st. 2, as amended by 19/25 (in force 22. 3. 2025): 'Ukoliko nije drugačije propisano odredbama ovog zakona', the chapter of the criminal procedure law 'Glava XIV. pod nazivom "Dostavljanje pismena"' applies
  mutatis mutandis.
* ZP itself lays down no other day: čl. 56 st. 2 only names the two ways, and čl. 3 st. 1 tač. 8 says that delivery by post is by registered post to the registered address. Čl. 56 st. 3 had the decree's presumption, word for word but for
  'ovlašteni organ', until 19/25 replaced the article.
* Zakon o krivičnom postupku (ZKP) čl. 182 st. 1: documents go by post as a rule. Čl. 184 st. 1: 'Pismena za koja u ovom zakonu nije određeno da se moraju osobno dostaviti dostavljaju se također osobno', or to an adult member of the household
  and others named there. Čl. 186 st. 1: 'Potvrdu o izvršenom dostavljanju (dostavnicu) potpisuju primatelj i dostavljač. Primatelj će na dostavnici sam naznačiti dan prijema.' So delivery is the handing over, on the day noted. This follows from the
  articles together; no sentence says it in so many words.
* The chapter's own presumptions (a notice left behind čl. 183, the notice board čl. 185 st. 3 and 4, refusal čl. 187) are for a letter that could not be handed over. None counts from posting.

**Can the presumption be disproved?** The decree does not say so. The Constitutional Court of BiH read the same words of ZP čl. 56 st. 3 as 'oborivu zakonsku pretpostavku' and found them not in conformity with the right of access to a court, since the
defendant could disprove them only by a request under ZP čl. 93 and 94 within three months (U-18/22 of 22. 9. 2022, §§ 25, 26, with U-16/21, § 42; read on ustavnisud.ba in MH-3687). ZP čl. 93 st. 2: 'Sud će uvažiti prijedlog … ako okrivljeni može
dokazati da mu nije uručen prekršajni nalog …'. So disproof is written as an exception of the decree's rule, and the witness is a letter whose day of receipt the official has not proved. The federal chapter puts no such burden on the defendant: the
receipt (čl. 186) is for the sender to have. Were the presumption fixed, the proved cases would collide too (`conflict_if_fixed`).

**Why it matters.** The order is final if the defendant does not act in eight days from delivery (ZP čl. 55 st. 1 tač. 12, 58 st. 1). Handed over after three weeks, by the decree that time is over before the defendant holds the order.

**Model.** Conduct: the day, in working days after posting, on which the Office treats the order as delivered, or that it does not treat it as delivered. Two legal orders: no rule reconciles; a decree of a canton is not above a federal law.
-/

namespace BihLaw.Findings.Bih4252

/-- A misdemeanour order issued by the Office under the cantonal law. Dates are `YYYYMMDD`. -/
structure Case where
  /-- sent by post, otherwise handed over by the Office (decree čl. 31 st. 1) -/
  byPost : Bool
  /-- by registered post to the registered address (ZP čl. 3 st. 1 tač. 8) -/
  registeredToAddress : Bool
  /-- working days from posting until the letter was handed to the addressee or another person of ZKP čl. 184 st. 1; `none` if it never was -/
  handedAfter : Option Nat
  /-- one of the chapter's own presumptions applies: notice left, notice board, refusal (ZKP čl. 183, 185, 187) -/
  chapterPresumption : Bool
  /-- the official has proved that the letter was not handed over, or not by the fifth working day -/
  disproved : Bool
  /-- day of posting -/
  posted : Nat
  deriving Repr, DecidableEq

/-- `some n`: treated as delivered `n` working days after posting; `none`: not treated as delivered. -/
abbrev Treated := Option Nat

def decreeSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Uredba o uspostavljanju i vođenju Registra ličnih podataka o imovini i postupku provjere imovine nosioca javnih funkcija u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 25/19, 19/22", article }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Decree čl. 31 st. 3, quoted above, as a fixed rule. Condition: the order was sent by post. Compliant: delivery counts as made after five working days from posting. -/
def fixed : Norm Case Treated :=
  { source := decreeSource "čl. 31 st. 3"
    enacted := 20190628
    scope := fun s => s.byPost = true ∧ 20190628 ≤ s.posted
    deontic := .duty fun _ c => c = some 5 }

/-- The same as a presumption that the official may disprove (ZP čl. 93 st. 2; U-18/22, §§ 25, 26). -/
def presumed : Norm Case Treated :=
  { fixed with exceptions := [{ source := federalSource "čl. 93 st. 2", holds := fun s => s.disproved = true }] }

/-- ZP čl. 18 st. 2 with ZKP čl. 184 st. 1 and 186 st. 1, quoted above. Conditions: posted since 19/25 is in force, by registered post to the registered address, and none of the chapter's own presumptions applies. Compliant: the order is treated as
delivered on no other day than that of the handing over, and not at all if it was never handed over. -/
def actual : Norm Case Treated :=
  { source := federalSource "čl. 18 st. 2 (with Zakon o krivičnom postupku čl. 184 st. 1, 186 st. 1)"
    enacted := 20250322
    scope := fun s => 20250322 ≤ s.posted ∧ s.byPost = true ∧ s.registeredToAddress = true ∧ s.chapterPresumption = false
    deontic := .duty fun s c => ∀ n, c = some n → s.handedAfter = some n }

/-- Posted on Monday 2 March 2026 and handed to the official by the postman 15 working days later; the official has not proved the day. -/
def witness : Case :=
  { byPost := true, registeredToAddress := true, handedAfter := some 15, chapterPresumption := false, disproved := false, posted := 20260302 }

theorem presumed_applies {s : Case} (h : s.byPost = true ∧ 20190628 ≤ s.posted) (hd : s.disproved = false) : presumed.applies s :=
  ⟨h, fun e he => by cases List.mem_singleton.1 he; exact fun hp => Bool.false_ne_true (hd.symm.trans hp)⟩

/-- The Office posts an order on 2 March 2026 and the postman hands it to the official three weeks later; the official has not proved that day to the Office. By the decree the order counts as delivered after five working days; by the federal laws on no
other day than that of the handing over. -/
theorem conflict : GenuineConflict presumed actual :=
  ⟨witness,
    ⟨presumed_applies ⟨rfl, by decide⟩ rfl,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      fun _ h => absurd (h.2 5 h.1) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for a letter that was lost: the decree has it delivered, the federal laws do not. -/
theorem collide_lost : Collide presumed actual { witness with handedAfter := none } :=
  ⟨presumed_applies ⟨rfl, by decide⟩ rfl, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
    fun _ h => absurd (h.2 5 h.1) (by decide)⟩

/-! ## Controls -/

/-- If the presumption could not be disproved, a case with the day proved collides as well. -/
theorem conflict_if_fixed : GenuineConflict fixed actual :=
  ⟨{ witness with disproved := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      fun _ h => absurd (h.2 5 h.1) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Once the official has proved the day, the presumption falls and nothing collides. -/
theorem no_collision_if_disproved (s : Case) (h : s.disproved = true) : ¬ Collide presumed actual s :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) h

/-- The two agree on a letter handed over on the fifth working day. -/
theorem no_collision_fifth_day (s : Case) (h : s.handedAfter = some 5) : ¬ Collide presumed actual s :=
  fun hc => hc.2.2 (some 5) ⟨rfl, fun _ hn => h.trans hn⟩

/-- Before 19/25 the federal law did not bring in the chapter on service. -/
theorem no_collision_before_amendment (s : Case) (h : s.posted < 20250322) : ¬ Collide presumed actual s :=
  fun hc => absurd hc.2.1.1.1 (Nat.not_le.2 h)

/-- Čl. 26 of the decree ('U izvršavanju svojih nadležnosti koje se odnose na pokretanje prekršajnog postupka Ured je dužan da postupa po odredbama Zakona o prekršajima') if it took back čl. 31 st. 3 wherever the federal laws fix the day. -/
def presumedUnlessReferred : Norm Case Treated :=
  { fixed with exceptions := [{ source := decreeSource "čl. 26", holds := actual.scope }] }

/-- Then nothing collides. Not taken: čl. 31 is the decree's own rule on delivery, in the same chapter as čl. 26 and after it, and st. 3 would be left without its ordinary cases. -/
theorem no_conflict_if_reference_decides : ¬ GenuineConflict presumedUnlessReferred actual :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

end BihLaw.Findings.Bih4252
