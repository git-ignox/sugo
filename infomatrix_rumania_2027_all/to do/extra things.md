[[21-03-2026]]
## [[to do]]

**Fix three major issues:** 
- [x] Multiple selection exercises get stuck or cannot be verified when an incorrect option is chosen. ✅ 2026-03-21
- [x] Complete lessons in one mode unlock the next level across all modes. (wrong) ✅ 2026-03-21
- [x] Optimize the river rendering and fix the issue where it stops rendering around level 400. ✅ 2026-03-21
  
# multiple selection exercises get stuck:

When a user selects a wrong answer, the UI state disables the options but the "NEXT" (SIGUIENTE) button is forcefully hidden.

add a new flag.
# river rendering:

The `VistaMapa` creates a `Stack` with 500 animated widgets (`BotonNodoProgramado`), which causes rendering limits around node 400 and terrible performance

solution: culling the objects.

# completed lessons:

`leccionesCompletadas` map and `nivelMaximoDesbloqueado` variable for all courses.

i will implement a variable each.

