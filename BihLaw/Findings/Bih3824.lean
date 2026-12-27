import BihLaw.Defeasible

/-!
# BIH-3824: copy of one's own file: the institution may charge all material costs (Brčko Zakon o slobodi pristupa informacijama čl. 25 st. 3) vs the first copy of one's own data is free (state Zakon o zaštiti ličnih podataka čl. 14 st. 5, 17 st. 3)

Formalized in MH-2488: rejected, the District's law gives way.

**The District's law** (38/25):
* čl. 25 st. 3: 'Institucija Distrikta može tražiti od podnosioca zahtjeva naknadu svih materijalnih troškova, kao što su troškovi umnožavanja, …'. A power, not a duty.
* čl. 6 st. 4, among the principles of the law: 'Institucije Distrikta te svako fizičko ili pravno lice na koje se odnose odredbe ovog zakona dužni su dosljedno postupiti shodno propisima o zaštiti ličnih podataka.'
* čl. 12 st. 1: 'Lični podaci … obrađuju se u skladu sa zakonima'. Čl. 14: information is given free 'izuzev troškova iz člana 25 stava 3'; that names the costs and gives no wider power.

**The state law** (12/25), čl. 17 st. 3 with čl. 14 st. 5: the first copy of one's own data is 'bez naknade'.

**Reading.** Čl. 6 st. 4 binds the institution in all it does under this law, the use of the power of čl. 25 st. 3 included. The rules on data protection in force when the District's law was passed were those of 12/25, with the free first copy. So the
power gives way to them (`yields`) and is used where they allow a fee: other information, further copies, excessive requests. This is an inference from a general clause, not an 'osim ako': one could read čl. 6 st. 4 as protecting only the
data of third persons. Its words do not say so; `conflict_without_clause` is that reading. The laws of FBiH and RS have no such clause (BIH-3822, BIH-3823).
-/

namespace BihLaw.Findings.Bih3824

open BihLaw

/-- A request for a copy, made to an institution of the District. -/
structure Request where
  /-- the day, YYYYMMDD -/
  day : Nat
  /-- the applicant asks for a copy of data on themselves kept in a filing system -/
  ownData : Bool
  /-- copies of the same data already given to the person -/
  earlierCopies : Nat
  /-- a case where the state law allows a fee or does not reach (čl. 5 st. 3, 14 st. 5, 17 st. 4, 25 st. 1, 56, 116 st. 2) -/
  excepted : Bool
  deriving Repr

/-- Whether the institution charges the applicant for the copy. -/
abbrev Charges := Bool

def accessLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o slobodi pristupa informacijama u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 38/25", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- Čl. 25 st. 3 (quoted above): any applicant may be charged. Čl. 6 st. 4 makes it give way to the rules on data protection. -/
def mayCharge : Norm Request Charges :=
  { source := accessLaw "čl. 25 st. 3"
    scope := fun _ => True
    yields := fun src => src.act = "Zakon o zaštiti ličnih podataka"
    deontic := .permission fun _ _ => True }

/-- State law čl. 17 st. 3 with čl. 14 st. 5 (quoted above), applied since 5. 10. 2025 (čl. 120). -/
def firstCopyFree : Norm Request Charges :=
  { source := dataLaw "čl. 14 st. 5, čl. 17 st. 3"
    scope := fun r => 20251005 ≤ r.day ∧ r.ownData = true ∧ r.earlierCopies = 0
    exceptions := [{ source := dataLaw "čl. 5 st. 3, 14 st. 5, 17 st. 4, 25 st. 1, 56, 116 st. 2", holds := fun r => r.excepted = true }]
    deontic := .duty fun _ c => c = false }

/-- The District's law itself gives way: the state law's rule applies and the collision is no defect. -/
theorem settled : Settled firstCopyFree mayCharge := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

theorem not_genuine : ¬ GenuineConflict mayCharge firstCopyFree :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-! ## Controls -/

/-- The power keeps its use for everyone else: a further copy, or information that is not one's own data. -/
theorem power_kept (r : Request) (h : r.ownData = false ∨ 0 < r.earlierCopies) : ¬ firstCopyFree.applies r := by
  intro ha
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans ha.1.2.1)
  | inr h => exact Nat.ne_of_gt h ha.1.2.2

/-- The reading not taken: čl. 6 st. 4 says nothing about costs. -/
def withoutClause : Norm Request Charges := { mayCharge with yields := fun _ => False }

def witness : Request := { day := 20260601, ownData := true, earlierCopies := 0, excepted := false }

/-- Without the clause a charge for the first copy would be allowed by one law and forbidden by the other. -/
theorem conflict_without_clause : GenuineConflict withoutClause firstCopyFree := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, ⟨⟨by decide, rfl, rfl⟩, ?_⟩, true, trivial, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩
  intro e he
  simp only [firstCopyFree, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  simp [witness]

end BihLaw.Findings.Bih3824
