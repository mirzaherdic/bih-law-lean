import BihLaw.Defeasible

/-!
# BIH-2435, cross-check (MH-2276)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Read: Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde, čl. 56–63, 189–194;
Zakon o građevinskom zemljištu FBiH (67/05), čl. 63, 73–75 as they stood before the judgment U-64/17, and čl. 1–10, 62–97.

**Claim.** An investor developed land that others later build on. The canton refunds him by releasing him from the fee for
the use of building land; the federal law lets nobody be released from a fee it lays down.

## Readings

* *Release as repayment.* The investor is owed money, so the release could be seen as a set-off: the fee counts as paid out
  of the refund (`no_collision_if_setoff`). Not followed. The canton writes 'oslobađanje od obaveze uplate' (in one canton's
  spelling 'osobađanje od obveze uplate'), 'za određeni vremenski period', the words of the ban ('osloboditi obaveze
  plaćanja'), not that the fee is settled. And the federal law itself counts a credited earlier payment as a release that
  needs an exception: čl. 91 frees from the fee the person who 'platio takvu naknadu prije', and čl. 63 st. 6 has to name
  čl. 91 among its exceptions.
* *Reduction.* The canton also allows 'umanjenje'. The collision is proved for the full release only; that the canton could
  choose a reduction does not take the permission of a release away.
* *The reference to the federal law.* Cantonal čl. 59 st. 1 finances the development from the fees 'u skladu sa Zakonom o građevinskom zemljištu': so the fee is the federal one. The words
  say under which law the money is raised; they do not say that the release of the later article waits for that law's leave.
  Read so, the release would never be allowed for any payer the ban covers (`reference_empties_release`), and the article
  would lose one of its two ways of refund. An inference; the other reading is a control (`no_collision_if_reference`).
* *Time.* Čl. 73–75 and the words on the fee for use in čl. 63 st. 1–3 fell with the judgment U-64/17 (94/18 of
  23. 11. 2018). After it the ban no longer reaches this fee (`no_collision_after_judgment`).
-/

namespace BihLaw.Findings.Bih2435CrossCheck

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26", article }

def fed (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine (67/05)",
    gazette := "Službene novine Federacije BiH 67/05", article }

/-- What is decided on the fee for use for the period in question. -/
inductive Odluka where
  | punaNaplata
  | umanjenje
  | oslobadjanje
  deriving DecidableEq, Repr

structure Investitor where
  /-- Day of the decision, `YYYYMMDD`. -/
  dan : Nat
  /-- Developed the building land at the location with his own money. -/
  vlastitaSredstva : Bool
  /-- Building for other investors was later planned there. -/
  naknadnoDrugi : Bool
  /-- The development of the location is finished. -/
  uredjenjeOkoncano : Bool
  /-- KM still to be refunded after the share of his own building is taken off. -/
  preostaliPovrat : Nat
  /-- The municipal council's decision introduced the fee for use there (federal čl. 73 st. 1; for other building land
  čl. 83 st. 1). -/
  naknadaUvedena : Bool
  /-- Owner or user who owes the fee (federal čl. 75 st. 1). -/
  obveznik : Bool
  /-- A case of federal čl. 90 or 91: land allotted again after the revision of wartime allotments. -/
  slucaj90ili91 : Bool

/-- Čl. 61 st. 3: "Investitoru koji je uložio vlastita sredstva za uređenje građevinskog zemljišta na određenoj lokaciji
na kojoj je naknadno predviđeno građenje za potrebe drugih investitora, priznat će se pravo na povrat uloženih sredstava.";
st. 4: "Iznos povrata uloženih sredstava iz prethodnog stava će biti umanjen za iznos koji se računa za izgrađenu korisnu
površinu objekta. Povrat ovih sredstava će se obaviti kroz umanjenje ili oslobađanje od obaveze uplate naknade za korištenje
građevinskog zemljišta za određeni vremenski period." The law is in force since 6. 1. 2010
(15/09); the scope starts with the consolidated text of 30. 5. 2013, the one read. -/
def povrat : Norm Investitor Odluka :=
  { source := bpk "čl. 61 st. 3, 4",
    enacted := 20100106,
    scope := fun s => 20130530 ≤ s.dan ∧ s.vlastitaSredstva = true ∧ s.naknadnoDrugi = true ∧
      0 < s.preostaliPovrat,
    deontic := .permission fun _ o => o = .umanjenje ∨ o = .oslobadjanje }

/-- "… osim u slučajevima predviđenim čl. 90. i 91. ovog zakona" -/
def revizija : Exception Investitor :=
  { source := fed "čl. 63 st. 6; čl. 90, 91", holds := fun s => s.slucaj90ili91 = true }

/-- Čl. 63 st. 6: "Niko se ne može osloboditi obaveze plaćanja naknade utvrđene ovim zakonom, osim u slučajevima
predviđenim čl. 90. i 91. ovog zakona, …"; the fees are those of st. 1, the third 'naknada za korištenje gradskog
građevinskog zemljišta', introduced by the council's decision (čl. 73 st. 1) and owed by the persons of čl. 75. The window
runs from the publication of 67/05 (30. 11. 2005) to the publication of the judgment (23. 11. 2018). -/
def zabrana : Norm Investitor Odluka :=
  { source := fed "čl. 63 st. 1, 6",
    enacted := 20030516,
    scope := fun s => 20051130 ≤ s.dan ∧ s.dan < 20181123 ∧ s.naknadaUvedena = true ∧ s.obveznik = true,
    exceptions := [revizija],
    deontic := .duty fun _ o => o ≠ .oslobadjanje }

def witness : Investitor :=
  { dan := 20170601, vlastitaSredstva := true, naknadnoDrugi := true, uredjenjeOkoncano := true,
    preostaliPovrat := 20000, naknadaUvedena := true, obveznik := true, slucaj90ili91 := false }

/-- On 1 June 2017 an investor who owns business premises in a town of the canton, where the council has introduced the fee
for use, is still owed 20,000 KM for streets and pipes he built at his own cost; the land beside them has since been planned
for others. The canton lets the refund be made by releasing him from the fee for some years. The federal law lets nobody be
released from that fee, and his is no case of revision of wartime allotments. -/
theorem conflict : GenuineConflict povrat zabrana := by
  refine ⟨witness, ⟨⟨by simp [povrat, witness], by simp [povrat]⟩,
    ⟨by simp [zabrana, witness], by simp [zabrana, revizija, witness]⟩, ?_⟩,
    unsettled_of_order_ne (by simp [povrat, zabrana, bpk, fed]) (fun h => h) (fun h => h)⟩
  exact ⟨.oslobadjanje, Or.inr rfl, by simp⟩

/-! ## Controls: the readings not followed -/

/-- The ban if a fee set off against a debt still owed to the payer counts as paid. -/
def zabranaPrijeboj : Norm Investitor Odluka :=
  { zabrana with deontic := .duty fun s o => o = .oslobadjanje → 0 < s.preostaliPovrat }

theorem no_collision_if_setoff (s : Investitor) : ¬ Collide povrat zabranaPrijeboj s := by
  intro ⟨ha, _, _, _, hn⟩
  simp only [povrat, Norm.applies] at ha
  exact hn fun _ => by omega

theorem no_collision_after_judgment (s : Investitor) (h : 20181123 ≤ s.dan) : ¬ Collide povrat zabrana s := by
  intro ⟨_, hb, _⟩
  exact absurd hb.1.2.1 (Nat.not_lt.2 h)

/-- The cantonal permission if 'u skladu sa Zakonom o građevinskom zemljištu' subjects it to the federal ban. -/
def povratUzUpucivanje : Norm Investitor Odluka :=
  { povrat with exceptions := [{ source := bpk "čl. 59 st. 1", holds := zabrana.applies }] }

theorem no_collision_if_reference (s : Investitor) : ¬ Collide povratUzUpucivanje zabrana s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_cons_self ..) hb

/-- Under that reading the permission governs no payer of the fee outside the revision cases while the fee existed. -/
theorem reference_empties_release (s : Investitor) (h : zabrana.applies s) : ¬ povratUzUpucivanje.applies s :=
  fun ha => ha.2 _ (List.mem_cons_self ..) h

end BihLaw.Findings.Bih2435CrossCheck
