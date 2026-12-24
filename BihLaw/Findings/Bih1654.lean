import BihLaw.Findings.Bih1652

/-!
# BIH-1654: sockets in the public rooms of a public building in Kanton Sarajevo: at 40 cm (KS Uredba 5/00 Prilog tač. 1.9, 5.1.4) vs between 90 and 120 cm (FBiH Uredba 48/09 čl. 29 st. 1 tač. 4)

Formalized in MH-1218. Sources, the description of the building and the federal exceptions are those of BIH-1652.

* KS Prilog tač. 5.1.4: 'U javnim prostorijama treba izvesti univerzalnu električnu instalaciju i signalizaciju.' (part 5, 'Javne zgrade')
* KS Prilog tač. 1.9: 'Pod univerzalnom električnom instalacijom i signalizacijom, u smislu ove uredbe, smatra se: … utičnica za
  svjetiljku, televizor, telefon i dr. na visini od 40 cm; utičnica u kuhinji iznad radne plohe na visini od 100 cm; utičnica iznad kreveta
  na visini od 80 cm; …'
* FBiH čl. 29 st. 1: 'Elektro instalacije moraju … imati: … 3) utičnicu u pristupačnoj kuhinji neposredno iznad radne plohe, 4) ostale
  utičnice postavljene u rasponu visina od 90 do 120 cm'.
* Čl. 29 is brought into a room by the article on that room: čl. 16 st. 2 tač. 13 (entrance), čl. 17 st. 1 tač. 10 (corridors), čl. 18 st. 1
  tač. 4 (WC), čl. 21 st. 1 tač. 6 (room, classroom, workroom), each named for the building in čl. 44.

**Two sets of sockets do not help.** The conduct is the list of heights of all sockets of the room but the one above a kitchen worktop. The
cantonal duty is taken at its weakest: at least one socket at 40 cm. 'Ostale utičnice' are all the others, so the federal duty binds
every one of them. One socket at 40 cm breaks it, however many others stand at 90 to 120 cm.

**A fixed height.** Tač. 1.9 says 'na visini od 40 cm' and, for the call panel in the same list, 'od 90 - 120 cm': where a range is meant it
is written. 'Treba' is this decree's usual word for a duty (tač. 1.5, 2.4, 4.3).

**Čl. 1 st. 2** (a condition 'većeg stepena pristupačnosti'): whether a lower socket is one is for the authority to say, as in BIH-1652. The
theorem has the hypothesis that it has not found so.

The socket above a bed (80 cm) is left out: public rooms have no beds, and in the flats of tač. 6.4 the federal duty has other conditions.
-/

namespace BihLaw.Findings.Bih1654

open BihLaw BihLaw.Findings.Bih1652

structure Room where
  building : Building
  /-- 'javna prostorija' of the building (KS tač. 5.1.4). -/
  publicRoom : Bool
  /-- one of the spaces whose article requires the installations of čl. 29 and which čl. 44 names for the building. -/
  underArt29 : Bool
  deriving DecidableEq, Repr

/-- KS tač. 5.1.4 with 1.9. Conditions encoded: a public building, a public room. Conduct: the heights in centimetres of the sockets not
above a kitchen worktop. Compliant: there is one at 40 cm. -/
def cantonal : Norm Room (List Nat) :=
  { source := cantonSrc "Prilog tač. 1.9"
    enacted := 20000411
    scope := fun r => r.building.publicKS = true ∧ r.publicRoom = true
    deontic := .duty fun _ hs => 40 ∈ hs }

/-- Čl. 29 st. 1 tač. 4. Conditions encoded: a building of čl. 5, a space to which čl. 29 applies; exceptions of čl. 1 st. 2, 52 and 53.
Compliant: every such socket is between 90 and 120 cm. -/
def federal : Norm Room (List Nat) :=
  { source := decreeSrc "čl. 29 st. 1 tač. 4"
    enacted := 20090804
    scope := fun r => r.building.inFed ∧ r.underArt29 = true
    exceptions := [greater Room, heritage Room.building, nature Room.building]
    deontic := .duty fun _ hs => ∀ h ∈ hs, 90 ≤ h ∧ h ≤ 120 }

/-- The entrance hall of a new school. -/
def witness : Room := { building := school, publicRoom := true, underArt29 := true }

/-- The witness in words: the entrance hall of a new school in Kanton Sarajevo. Tač. 5.1.4 and 1.9 require a socket at 40 cm for a lamp,
television or telephone; čl. 16 st. 2 tač. 13 with čl. 29 st. 1 tač. 4 requires every socket there between 90 and 120 cm. -/
theorem conflict (h : ¬ (greaterDegree Room).Holds witness) : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨⟨Or.inl rfl, rfl⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · exact h
    · exact Bool.noConfusion
    · exact Bool.noConfusion
  · intro hs ⟨h1, h2⟩
    exact absurd (h2 40 h1).1 (by decide)

/-- Control: where the authority finds the lower socket to be a condition of a greater degree of accessibility, nothing collides. -/
theorem no_collision_if_greater (r : Room) (h : (greaterDegree Room).Holds r) : ¬ Collide cantonal federal r :=
  not_collide_of_defeated_right ⟨greater Room, List.mem_cons_self _ _, h⟩

end BihLaw.Findings.Bih1654
