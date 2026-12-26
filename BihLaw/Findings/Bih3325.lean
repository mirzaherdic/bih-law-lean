import BihLaw.Defeasible

/-!
# BIH-3325: court action against the final ban of a peaceful assembly in Unsko-sanski kanton: 3 days (Zakon o slobodi mirnog okupljanja čl. 18 st. 5) vs 30 days (FBiH Zakon o upravnim sporovima čl. 18 st. 2)

Formalized in MH-2379.

* **Cantonal law** ("ZSMO"): Zakon o slobodi mirnog okupljanja, Službeni glasnik Unsko-sanskog kantona 4/24, in force 20. 2. 2024 (čl. 35). Čl. 17: the police
  ban an assembly by a ruling; čl. 18 st. 1, 2, 4: the organiser appeals to the Ministry of the Interior, which decides; st. 5: 'Protiv rješenja iz stava (4) ovog
  člana organizator može u roku od 3 dana od zaprimanja rješenja pokrenuti upravni spor kod nadležnog suda koji o tužbi odlučuje po hitnom postupku.'
* **Law on administrative disputes** ("ZUS"): Službene novine Federacije BiH 9/05, in force 24. 2. 2005 (čl. 78). Čl. 18, second paragraph (printed without a number): 'Tužba
  se podnosi u roku od 30 dana od dana dostavljanja upravnog akta stranci koja podnosi tužbu.' Čl. 25 st. 1: the court rejects an action it finds
  'neblagovremena (član 18.)'. Čl. 5: 'Upravne sporove rješava kantonalni sud …'.

**Both govern.** ZUS covers acts of cantonal administrative bodies (čl. 1, 4) that decide on a right in an administrative matter (čl. 8), made at second instance
(čl. 9 st. 1). ZSMO itself calls the action an 'upravni spor', which ZUS allows only against such an act (čl. 8 st. 1), and names no other court than the
competent one. None of the exclusions of ZUS čl. 11 fits.

**The conduct** is the court's: whether it treats the action as brought in time. The organiser can honour both limits by suing within three days.

**Priority.** A cantonal and a federal law: neither the later nor the special rule orders them. ZUS čl. 18 has no reservation for another law, while čl. 17 st. 1 of
the same law has one ('ako zakonom nije drugačije određeno'); so the open question of BIH-0381, on such a reservation in the law on administrative procedure, does
not arise. ZSMO čl. 3 calls in only the law on administrative procedure, for what it does not regulate.

**Reading not taken.** The three days as a fast track, with the ordinary 30 days beside it: an action within three days is decided urgently, a later one in the
ordinary way. Then nothing collides (`no_conflict_if_fast_track`). St. 5 knows one action and one period, and the urgent procedure is described as how the court
decides on 'tužbi', not as something the three days earn.

Not raised here: whether a canton may regulate administrative disputes at all (competence). Action against silence (ZUS čl. 10, 20) is outside: there is no ruling
to receive.
-/

namespace BihLaw.Findings.Bih3325

open BihLaw

/-- An action before the cantonal court against a ruling of an administrative body, brought by the party that received it. -/
structure Action where
  /-- The ruling is an administrative act that can be attacked in an administrative dispute (ZUS čl. 1, 4, 8, 9, 11). -/
  reviewableAct : Bool
  /-- The ruling is the USK Ministry's on the organiser's appeal against the ban of a peaceful assembly, and the organiser sues (ZSMO čl. 18 st. 4, 5). -/
  assemblyBanByOrganiser : Bool
  /-- Days between the receipt of the ruling and the action. -/
  day : Nat
  deriving Repr

/-- What the court does with the action. -/
inductive Treatment where
  | inTime
  | late
  deriving DecidableEq, Repr

/-- An action period of `n` days. -/
def Within (n : Nat) (a : Action) (c : Treatment) : Prop := c = .inTime ↔ a.day ≤ n

def zsmo : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o slobodi mirnog okupljanja",
    gazette := "Službeni glasnik Unsko-sanskog kantona 4/24", article := "čl. 18 st. 5" }

/-- ZSMO čl. 18 st. 5 (quoted above). Conditions: the Ministry's ruling on the appeal, the organiser sues. Compliant: in time exactly within three days. -/
def threeDays : Norm Action Treatment :=
  { source := zsmo
    enacted := 20240220
    scope := fun a => a.assemblyBanByOrganiser = true
    deontic := .duty fun a c => Within 3 a c }

/-- ZUS čl. 18, second paragraph, with čl. 25 st. 1 (quoted above). Condition: an act open to an administrative dispute, delivered to the party that sues.
Compliant: in time exactly within 30 days. -/
def thirtyDays : Norm Action Treatment :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnim sporovima",
        gazette := "Službene novine Federacije BiH 9/05", article := "čl. 18 st. 2" }
    enacted := 20050224
    scope := fun a => a.reviewableAct = true
    deontic := .duty fun a c => Within 30 a c }

/-- The Ministry rejects the organiser's appeal against a ban; the organiser receives the ruling and sues ten days later. -/
def witness : Action := { reviewableAct := true, assemblyBanByOrganiser := true, day := 10 }

/-- They collide on every action brought from the 4th to the 30th day. -/
theorem collide_of (a : Action) (hr : a.reviewableAct = true) (hb : a.assemblyBanByOrganiser = true) (h3 : 3 < a.day) (h30 : a.day ≤ 30) :
    Collide threeDays thirtyDays a :=
  ⟨Norm.applies_of_no_exceptions rfl hb, Norm.applies_of_no_exceptions rfl hr,
    fun _ ⟨h1, h2⟩ => absurd (h1.1 (h2.2 h30)) (Nat.not_le_of_lt h3)⟩

/-- The witness in words: the organiser of an assembly banned in Bihać receives the Ministry's ruling and sues on the tenth day. Under the cantonal law the
action is late; under the federal law it is in time and the court may not reject it as late. The court does one or the other. -/
theorem conflict : GenuineConflict threeDays thirtyDays :=
  ⟨witness, collide_of witness rfl rfl (by decide) (by decide),
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Within three days the two laws agree. -/
theorem no_collision_within_three (a : Action) (h : a.day ≤ 3) : ¬ Collide threeDays thirtyDays a :=
  fun ⟨_, _, hc⟩ => hc .inTime ⟨⟨fun _ => h, fun _ => rfl⟩, ⟨fun _ => Nat.le_trans h (by decide), fun _ => rfl⟩⟩

/-- After thirty days too: late under both. -/
theorem no_collision_after_thirty (a : Action) (h : 30 < a.day) : ¬ Collide threeDays thirtyDays a :=
  fun ⟨_, _, hc⟩ => hc .late
    ⟨⟨fun h' => Treatment.noConfusion h', fun h' => absurd h' (by omega)⟩, ⟨fun h' => Treatment.noConfusion h', fun h' => absurd h' (by omega)⟩⟩

/-- The reading not taken: st. 5 only lets the organiser use an urgent track within three days. -/
def fastTrack : Norm Action Treatment :=
  { threeDays with deontic := .permission fun a c => a.day ≤ 3 ∧ c = .inTime }

theorem no_conflict_if_fast_track : ¬ GenuineConflict fastTrack thirtyDays :=
  fun ⟨_, ⟨_, _, _, h, hn⟩, _⟩ => hn ⟨fun _ => Nat.le_trans h.1 (by decide), fun _ => h.2⟩

end BihLaw.Findings.Bih3325
