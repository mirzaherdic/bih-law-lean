import BihLaw.Defeasible

/-!
# BIH-4101: fine up to twenty times the damage for a misdemeanour under the Brčko law on banks (čl. 19 st. 4) vs at most 10.000 KM for a natural person and 200.000 KM for a legal person (Zakon o prekršajima Brčko distrikta BiH čl. 12 st. 5)

Formalized in MH-3556, on the shape of BIH-3804 (the lowest fine of the same article) and BIH-3737 (the highest fine in the RS law).

* Law on banks ("BL"; 5/03, adopted 11. 3. 2003; 19/07 and 3/22 did not touch čl. 19) čl. 19 st. 4: 'Za prekršaje iz stavova 1 i 2 ovog člana može se u srazmjeri s visinom pričinjene štete ili neizvršene obaveze izreći novčana kazna koja ne prelazi
  dvadesetostruki iznos pričinjene štete ili neizvršene obaveze koja je predmet prekršajne prijave.'
* The offenders of st. 1 and 2 are banks and a 'pravno ili fizičko lice', for instance one that 'se … bavi primanjem novčanih depozita i daje kredite u Distriktu bez dozvole agencije za bankarstvo' (st. 2 t. 1). The responsible person has a range of their own (st. 5).
* Misdemeanour law ("ZP") čl. 12 st. 5: 'Za prekršaj propisan zakonom novčana kazna se može propisati, za fizičko lice do 10.000,00 KM, za odgovorno lice u pravnom licu i preduzetnika do 20.000,00 KM, a za pravno lice do 200.000,00 KM.'
* ZP čl. 12 st. 7: only 'Za prekršaje iz oblasti poreza i carina' may fines be laid down 'u višestrukom iznosu' of the sum owed or the value of the goods, 'ali ne u iznosu većem od 200.000,00 KM'.

**When do the limits date from? 6/22** (adopted 9. 2. 2022), which set these amounts. In 24/07 (then st. 4; read in the Assembly's PDF) they were 1.500, 3.000 and 15.000 KM, so the fine was over the limit from the start (`conflict_since_2007`).

**Does čl. 12 st. 5, worded for whoever lays a fine down, reach the power to fine under an older law? Read here: yes.** St. 3 takes the limit of st. 4, which has the same words 'može se propisati', as the bound of the fine the court imposes. St. 5 is the
other end of the same limits. St. 7 opens a multiple for taxes and customs only and caps it; an older multiple without a cap in another field would stand outside every rule of the article. And since no law binds later laws, st. 5 would otherwise
limit no law. This is an inference, and weaker than for the lowest fine: no sentence ties the court to st. 5 itself, čl. 4 speaks to the Assembly, and the ZP has no clause on contrary laws and no order to align them. If st. 5 speaks to the
legislator only, nothing collides (`no_conflict_if_legislator_only`).

**Two provisions that do not settle it.**
* ZP čl. 93 st. 2 ends contrary provisions of other laws that 'se odnose na vođenje prekršajnog postupka od strane drugih organa'. It ends the proceedings before the agency's commission (BL čl. 19 st. 1, 2), not the amount of the fine: the court now fines.
* BL čl. 19 st. 9: 'Prekršajni postupak … vodi se u skladu sa odgovarajućim entitetskim zakonom o prekršajima.' This is on the conduct of the proceedings, not on sanctions. If it brought in the entity law whole in place of the ZP, the limit of the ZP would
  not apply (`no_conflict_if_entity_law_whole`).

Modelling choices. Conduct: the fine imposed, in KM. The fine of st. 4 is a power ('može se'), so a permission. 'U srazmjeri': only whole multiples of the damage are taken as allowed, from one to twenty times. The text may allow more, and the
collision needs no more. The permission is not cut down to the limit: a fine within both is possible (`shared_amounts`).

Priority: one order and rank, no clause. The law on banks is narrower and earlier, the limit general and later: the principles point opposite ways.
-/

namespace BihLaw.Findings.Bih4101

/-- The classes of offender of ZP čl. 12 st. 5. -/
inductive Offender where
  /-- 'Fizičko lice' who is not an entrepreneur. -/
  | natural
  | entrepreneur
  /-- 'Odgovorno lice u pravnom licu'. -/
  | responsible
  | legal
  deriving Repr, DecidableEq

/-- Where the misdemeanour is laid down. -/
inductive Origin where
  /-- BL čl. 19 st. 1 or 2. -/
  | banks
  /-- A law, in the field of taxes and customs (ZP čl. 12 st. 7). -/
  | taxOrCustoms
  | otherLaw
  /-- 'Drugi propis Skupštine' (ZP čl. 12 st. 6). -/
  | otherRegulation
  deriving Repr, DecidableEq

structure Case where
  offender : Offender
  origin : Origin
  /-- The damage caused or the obligation not performed that the report is about, in KM (0: none). -/
  damage : Nat
  deriving Repr, DecidableEq

/-- BL čl. 19 st. 4 (quoted above). Conditions: a misdemeanour of st. 1 or 2; an offender named there, so not the responsible person; damage or an obligation not performed. Allowed: a fine in proportion, up to twenty times that sum. Dated by the last day
on which an act published in 2003 can have entered into force on the eighth day (čl. 23), since the day of publication was not found. -/
def multiple : Norm Case Nat :=
  { source := { jurisdiction := .brcko, rank := .law, act := "Zakon o bankama u Brčko distriktu Bosne i Hercegovine",
                gazette := "Službeni glasnik Brčko distrikta BiH 5/03, 19/07, 3/22", article := "čl. 19 st. 4" }
    enacted := 20040108
    scope := fun c => c.origin = .banks ∧ c.offender ≠ .responsible ∧ 0 < c.damage
    deontic := .permission fun c f => ∃ k, 1 ≤ k ∧ k ≤ 20 ∧ f = k * c.damage }

/-- The highest fine of ZP čl. 12 st. 5 for each class, in KM. -/
def highest : Offender → Nat
  | .natural => 10000
  | .entrepreneur => 20000
  | .responsible => 20000
  | .legal => 200000

def zpSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- ZP čl. 12 st. 7: taxes and customs have a measure of their own. -/
def taxes : Exception Case := { source := zpSource "čl. 12 st. 7", holds := fun c => c.origin = .taxOrCustoms }

/-- ZP čl. 12 st. 5 (quoted above), read as reaching the court. Condition: 'prekršaj propisan zakonom'. Compliant: no more than the highest fine of the class. Dated by the adoption of 6/22, the earliest day possible, since the day of publication was
not found. -/
def limit : Norm Case Nat :=
  { source := zpSource "čl. 12 st. 5"
    enacted := 20220209
    scope := fun c => c.origin ≠ .otherRegulation
    exceptions := [taxes]
    deontic := .duty fun c f => f ≤ highest c.offender }

theorem limit_applies {c : Case} (h : c.origin = .banks) : limit.applies c := by
  refine ⟨fun h' => ?_, fun e he => ?_⟩
  · rw [h] at h'; cases h'
  · cases he with
    | head => intro h'; exact Origin.noConfusion (h.symm.trans h')
    | tail _ he => cases he

/-- They collide for every offender and every sum whose twentyfold is over the limit of the class. -/
theorem collide {c : Case} (h : multiple.scope c) (hd : highest c.offender < 20 * c.damage) : Collide multiple limit c :=
  ⟨Norm.applies_of_no_exceptions rfl h, limit_applies h.1, 20 * c.damage, ⟨20, by decide, by decide, rfl⟩, Nat.not_le_of_lt hd⟩

theorem narrower : MoreSpecific multiple limit :=
  ⟨fun _ h h' => Origin.noConfusion (h.1.symm.trans h'), ⟨.natural, .otherLaw, 0⟩, fun h => Origin.noConfusion h, fun h => Origin.noConfusion h.1⟩

theorem later : PrevailsBy .posterior limit multiple := ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- A natural person takes deposits without a licence and causes damage of 50.000 KM. -/
def witness : Case := { offender := .natural, origin := .banks, damage := 50000 }

theorem witness_scope : multiple.scope witness := ⟨rfl, by decide, by decide⟩

/-- The witness in words: a natural person takes deposits in the District without the licence of an agency and causes damage of 50.000 KM. The law on banks allows a fine of up to 1.000.000 KM; under the misdemeanour law a fine for a natural person goes no
higher than 10.000 KM. The earlier special law and the later general one point opposite ways. -/
theorem conflict : GenuineConflict multiple limit :=
  ⟨witness, collide witness_scope (by decide), unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ later⟩

/-- A fine equal to the damage, the plainest proportion, is already five times over the limit. -/
theorem single_amount_over : (∃ k, 1 ≤ k ∧ k ≤ 20 ∧ 50000 = k * witness.damage) ∧ ¬ 50000 ≤ highest witness.offender :=
  ⟨⟨1, by decide, by decide, rfl⟩, by decide⟩

/-- The same for a company with the same damage: 1.000.000 KM against 200.000 KM. -/
theorem conflict_legal_person : GenuineConflict multiple limit :=
  ⟨{ witness with offender := .legal }, collide ⟨rfl, by decide, by decide⟩ (by decide), unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ later⟩

/-- Where twenty times the damage stays within the limit, nothing collides. -/
theorem shared_amounts {c : Case} (hd : 20 * c.damage ≤ highest c.offender) : ¬ Collide multiple limit c := by
  intro ⟨_, _, f, ⟨k, _, hk, hf⟩, hn⟩
  apply hn
  show f ≤ highest c.offender
  rw [hf]
  exact Nat.le_trans (Nat.mul_le_mul_right _ hk) hd

/-- The limits of 24/07 (then st. 4). That text did not name the entrepreneur, a natural person. -/
def highest2007 : Offender → Nat
  | .natural => 1500
  | .entrepreneur => 1500
  | .responsible => 3000
  | .legal => 15000

def limit2007 : Norm Case Nat :=
  { limit with source := zpSource "čl. 12 st. 4 (24/07)", enacted := 20070626, deontic := .duty fun c f => f ≤ highest2007 c.offender }

/-- The result does not turn on the date of the amounts: the limits of 2007 were lower, and also later than the law on banks. -/
theorem conflict_since_2007 : GenuineConflict multiple limit2007 :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_scope, limit_applies rfl, 50000, ⟨1, by decide, by decide, rfl⟩, show ¬ 50000 ≤ 1500 by decide⟩,
   unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- The reading not taken: čl. 12 st. 5 asks nothing of the court. -/
def limitForLegislator : Norm Case Nat := { limit with deontic := .duty fun _ _ => True }

theorem no_conflict_if_legislator_only : ¬ GenuineConflict multiple limitForLegislator :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

/-- The reading not taken: BL čl. 19 st. 9 puts the entity misdemeanour law, sanctions included, in the place of the ZP. -/
def entityLaw : Exception Case :=
  { source := { multiple.source with article := "čl. 19 st. 9" }, holds := fun c => c.origin = .banks }

theorem no_conflict_if_entity_law_whole : ¬ GenuineConflict multiple { limit with exceptions := [taxes, entityLaw] } :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨entityLaw, .tail _ (.head _), h.1.1.1.1⟩) h

/-- The two rules divided by class of offender, each for one class. -/
def multipleFor (o : Offender) : Norm Case Nat := { multiple with scope := fun c => multiple.scope c ∧ c.offender = o }

def limitFor (o : Offender) : Norm Case Nat := { limit with scope := fun c => limit.scope c ∧ c.offender = o }

/-- The result is the same when both rules are divided by class. -/
theorem conflict_by_class : GenuineConflict (multipleFor .natural) (limitFor .natural) :=
  ⟨witness,
   ⟨Norm.applies_of_no_exceptions rfl ⟨witness_scope, rfl⟩, ⟨⟨(limit_applies rfl).1, rfl⟩, (limit_applies (c := witness) rfl).2⟩,
    50000, ⟨1, by decide, by decide, rfl⟩, show ¬ 50000 ≤ 10000 by decide⟩,
   unsettled_specialis_posterior
     ⟨rfl, rfl, fun t h => ⟨narrower.1 t h.1, h.2⟩, ⟨.natural, .otherLaw, 0⟩, ⟨fun h => Origin.noConfusion h, rfl⟩, fun h => Origin.noConfusion h.1.1⟩
     ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih4101
