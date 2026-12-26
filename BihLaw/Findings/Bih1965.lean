import BihLaw.Defeasible

/-!
# BIH-1965: primary schools as an own competence of the municipalities in Unsko-sanski kanton: not applied until three amending laws are in force (USK čl. 99 st. 2) vs to be transferred, with the funds, within six months of 7. 9. 2006 (FBiH 49/06 čl. 8 st. 3, 58 st. 2, 59)

Formalized in MH-1753. Federal law: Službene novine Federacije BiH 49/06, in force on 7. 9. 2006. Cantonal law: Službeni glasnik Unsko-sanskog kantona 8/11, in force on 28. 5. 2011.

Modelling choices.
* Situation: a day, and whether the three amending laws the cantonal paragraph waits for are in force and the funds have been moved. Conduct: how the canton
  arranges the founding, running and financing of primary schools. Preschool institutions (the 13th indent, item i) follow the same two rules.
* **What 49/06 čl. 59 does.** 'Prijenos … počet će istovremeno s prijenosom sredstava' ties the competence to the funds: neither goes without the other. It says
  how the canton transfers, not whether or when; čl. 58 st. 2 says when. Read as making the transfer wait for as long as the canton moves no funds, it would
  empty the six months. So the duty is to transfer both by 7. 3. 2007.
* Even on the other reading (the duty begins only once the funds are there: `transferOnceFunded`) the laws collide where the funds were moved before all three
  amending laws are in force (`conflict_if_funds_first`), because the cantonal paragraph waits for the laws, not for the funds. Without funds nothing
  collides on that reading (`no_collision_if_unfunded`).
* Čl. 8 st. 2 lets competences be limited 'u slučajevima i u okvirima utvrđenim ustavom i zakonom'. The duty of čl. 58 st. 2 has no such reservation, and the
  collision rests on it alone.
* The canton can end the situation by passing the laws (`no_collision_after_laws`). Until it does, both norms govern.
* The Constitution (čl. III.4 b, V.2) leaves powers in education to the canton save where the majorities differ. Whether 49/06 may order this transfer is BIH-2281;
  it is a question about 49/06, not about whether the two laws collide.
* The cantonal law is later than 49/06, so čl. 58 st. 4 of 49/06 does not reach it. Two legal orders: neither the later nor the special law prevails.
-/

namespace BihLaw.Findings.Bih1965

open BihLaw

structure Case where
  /-- the day, as YYYYMMDD -/
  day : Nat
  /-- the law amending the law on the allocation of public revenue is in force -/
  revenueLaw : Bool
  /-- the law amending the law on primary and general secondary education is in force -/
  schoolLaw : Bool
  /-- the law amending the law on preschool education is in force -/
  preschoolLaw : Bool
  /-- the canton has already moved the funds for primary schools to the municipalities -/
  fundsMoved : Bool
  deriving Repr

/-- All three laws čl. 99 st. 2 waits for are in force. -/
def Case.lawsInForce (c : Case) : Prop := c.revenueLaw = true ∧ c.schoolLaw = true ∧ c.preschoolLaw = true

/-- How the canton arranges the competence on that day. -/
structure Arrangement where
  /-- the municipality holds the founding, running and financing of primary schools as its own competence -/
  municipal : Bool
  /-- the funds for it are with the municipality -/
  funded : Bool
  deriving DecidableEq, Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/06, 51/09", article }

/-- 49/06 čl. 58 st. 2: "Federacija BiH i kantoni dužni su … izvršiti prijenos poslova i nadležnosti, kao i odgovornosti dodijeljenih jedinicama lokalne
samouprave ovim zakonom u roku od šest mjeseci od dana njegovog stupanja na snagu." Čl. 8 st. 3, 14th indent, assigns "osnivanje, upravljanje, finansiranje i
unapređenje ustanova osnovnog obrazovanja". Čl. 59: "Prijenos … počet će istovremeno s prijenosom sredstava potrebnih za njihovo obavljanje." In force on
7. 9. 2006, so the six months ended on 7. 3. 2007. -/
def transfer : Norm Case Arrangement :=
  { source := fbih "čl. 58 st. 2, čl. 8 st. 3, čl. 59"
    enacted := 20060907
    scope := fun c => 20070307 < c.day
    deontic := .duty fun _ a => a.municipal = true ∧ a.funded = true }

/-- USK čl. 99 st. 2: "Odredbe člana 12. stav (3), tačke i) i j) ovog Zakona neće se primjenjivati do stupanja na snagu" of the laws amending the laws on the
allocation of public revenue, on primary and general secondary education and on preschool education. Item j: "osnivanje, upravljanje, finansiranje i
unapređenje ustanova osnovnog obrazovana". In force on 28. 5. 2011 (čl. 101). 'Do stupanja na snagu' of three laws joined by commas: until all are in force. -/
def suspended : Norm Case Arrangement :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := "čl. 99 st. 2" }
    enacted := 20110528
    scope := fun c => 20110528 ≤ c.day ∧ ¬ c.lawsInForce
    deontic := .duty fun _ a => a.municipal = false }

/-- From the entry into force of the cantonal law until the three laws are in force, every day is a collision. -/
theorem collide {c : Case} (hd : 20110528 ≤ c.day) (hl : ¬ c.lawsInForce) : Collide transfer suspended c :=
  ⟨Norm.applies_of_no_exceptions rfl (Nat.lt_of_lt_of_le (by decide) hd), Norm.applies_of_no_exceptions rfl ⟨hd, hl⟩,
    fun _ h => Bool.false_ne_true (h.2.symm.trans h.1.1)⟩

/-- The day the cantonal law entered into force: by its own words the laws it waits for were still to come. -/
def witness : Case := { day := 20110528, revenueLaw := false, schoolLaw := false, preschoolLaw := false, fundsMoved := false }

/-- The witness in words: on 28. 5. 2011 the cantonal law enters into force. A municipality sets out to found and finance a primary school. The federal law had the
canton hand over that competence with its funds by 7. 3. 2007; the cantonal law says that it is not applied until three laws are passed. -/
theorem conflict : GenuineConflict transfer suspended :=
  ⟨witness, collide (by decide) (fun h => Bool.false_ne_true h.1),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Once the three laws are in force the cantonal paragraph no longer stands in the way. -/
theorem no_collision_after_laws {c : Case} (h : c.lawsInForce) : ¬ Collide transfer suspended c :=
  fun hc => hc.2.1.1.2 h

/-- The other reading of čl. 59: the competence passes only once the funds have been moved. -/
def transferOnceFunded : Norm Case Arrangement :=
  { transfer with
    scope := fun c => 20070307 < c.day ∧ c.fundsMoved = true
    deontic := .duty fun _ a => a.municipal = true }

/-- On that reading too the laws collide: the funds are in the municipality's hands (by the canton's budget, say) and one of the three laws is missing. -/
theorem conflict_if_funds_first : GenuineConflict transferOnceFunded suspended :=
  ⟨{ witness with fundsMoved := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, fun h => Bool.false_ne_true h.1⟩,
      fun _ h => Bool.false_ne_true (h.2.symm.trans h.1)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On that reading nothing collides while no funds have been moved. -/
theorem no_collision_if_unfunded {c : Case} (h : c.fundsMoved = false) : ¬ Collide transferOnceFunded suspended c :=
  fun hc => Bool.false_ne_true (h.symm.trans hc.1.1.2)

end BihLaw.Findings.Bih1965
