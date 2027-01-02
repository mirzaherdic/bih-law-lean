import BihLaw.Defeasible

/-!
# BIH-2433, cross-check (MH-2276)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Read: Zakon o prostornom uređenju, čl. 60–67, 89–94;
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
* *Which fee.* The cantonal law introduces no fee for use, names no payer and no rate: čl. 65 and 66 take the fee as given by
  another law, and the only one that gives it is the federal law (čl. 63, 73–75). An inference; were it a fee of the
  canton's own, nothing would collide (`no_collision_if_own_fee`).
* *The repeal in čl. 63 st. 6* ('te se ovim stavljaju van snage sve odluke, uredbe i drugi propisi koje su u suprotnosti').
  The cantonal law is of 2004, the federal text of 67/05 was published in 2005. Read as ending an earlier cantonal law too,
  the clause would leave nothing to collide (`no_collision_if_repealed`). Not followed: the list goes from decisions to
  decrees to other 'propisi', so it speaks of acts below a law (čl. 95 names a repealed law by its title, and beside it only
  'podzakonski akti'); and the clause took effect, by čl. 97, on 16. 5. 2003, before the cantonal law was made. An
  inference.
* *Time.* Čl. 73–75 and the words on the fee for use in čl. 63 st. 1–3 fell with the judgment U-64/17 (94/18 of
  23. 11. 2018). After it the ban no longer reaches this fee (`no_collision_after_judgment`).
-/

namespace BihLaw.Findings.Bih2433CrossCheck

def hnk (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
    act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article }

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

/-- Čl. 65 st. 6: "Investitoru, koji je vlastitim sredstvima obavio uređenje zemljišta za gradnju na određenoj
lokaciji na kojoj je nakadno predviđena gradnja za potrebe drugih investitora, priznat će se pravo povrata uoženih
sredstava."; st. 7 takes off the amount that falls on the investor's own built useful area; st. 8: "Povrat sredstava iz
prethodnog stavka obavit će se neposredno kada se uređenje lokaliteta okonča kroz umanjenje ili osobađanje od obveze uplate
nadoknade za korištenje zemljišta za gradnju za određeno vremensko razdoblje." -/
def povrat : Norm Investitor Odluka :=
  { source := hnk "čl. 65 st. 6, 8",
    enacted := 20040616,
    scope := fun s => 20040616 ≤ s.dan ∧ s.vlastitaSredstva = true ∧ s.naknadnoDrugi = true ∧ s.uredjenjeOkoncano = true ∧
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
    unsettled_of_order_ne (by simp [povrat, zabrana, hnk, fed]) (fun h => h) (fun h => h)⟩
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

/-- The cantonal permission if the last clause of federal čl. 63 st. 6 ended it. -/
def povratUkinut : Norm Investitor Odluka :=
  { povrat with exceptions := [{ source := fed "čl. 63 st. 6", holds := fun s => 20051130 ≤ s.dan }] }

theorem no_collision_if_repealed (s : Investitor) : ¬ Collide povratUkinut zabrana s := by
  intro ⟨ha, hb, _⟩
  exact ha.2 _ (List.mem_cons_self ..) hb.1.1

/-- Decisions on two fees: the federal one and a fee of the canton's own. -/
def povratVlastita : Norm Investitor (Odluka × Odluka) :=
  { source := povrat.source, scope := povrat.scope,
    deontic := .permission fun _ o => o.1 = .punaNaplata ∧ (o.2 = .umanjenje ∨ o.2 = .oslobadjanje) }

def zabranaFederalna : Norm Investitor (Odluka × Odluka) :=
  { source := zabrana.source, scope := zabrana.scope, exceptions := zabrana.exceptions,
    deontic := .duty fun _ o => o.1 ≠ .oslobadjanje }

theorem no_collision_if_own_fee (s : Investitor) : ¬ Collide povratVlastita zabranaFederalna s := by
  intro ⟨_, _, o, h, hn⟩
  simp_all

end BihLaw.Findings.Bih2433CrossCheck
