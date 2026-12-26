# Smart-Traffic-Light-Controller-with-Pedestrian-Request
A finite state machine (FSM) that controls traffic lights for a main road, a side road, and a pedestrian crossing with verification using a self-checking testbench.
# System Specification
• Two traffic roads: Main (M) and Side (S).
• One pedestrian button (PB) controlling a crosswalk.
• A vehicle sensor (VS) on the side road.
• Traffic lights for both roads (RED, YELLOW, GREEN).
• Main road is green by default.
Functional Behavior:
1. Default: M-GREEN / S-RED.
2. If VS=1 or PB=1, finish M-GREEN, then M-YELLOW → ALL-RED → S-GREEN (or pedestrian
walk).
3. Side-GREEN lasts a fixed time, then S-YELLOW → ALL-RED → M-GREEN.
4. Pedestrian requests during side-green are queued for the next cycle.
5. Timers control minimum durations for green and yellow lights.
Each green state has a time out before checking next state. M at least 60s (may stay green as
long as VS=0 and PB=0). S exactly 40s exactly, and P exactly 40s. 
# State Encoding

## 1.1 State Transition Diagram

![Figure 1: State transition diagram.](images/advanced_state%20diagram.png)

## 1.2 State Encoding

Binary encoding was chosen as it is the most suitable and efficient encoding for this design. Since there are only 7 states, the design requires only 3 flip-flops. Because the design is implemented synchronously, there is no chance of a race condition occurring, meaning Gray encoding would be unnecessary. A one-hot encoding would require 7 flip-flops, making it more costly to implement.

The state encoding table can be observed in Table 1.

**Table 1: State Encoding Table**

| State | Encoding |
|---|---|
| M_Green | 000 |
| M_Yellow | 001 |
| All_Red1 | 010 |
| S_Green | 011 |
| S_Yellow | 100 |
| All_Red2 | 101 |
| W_Green | 110 |

## 1.3 State Transition Logic

The system specifications include two traffic roads: Main (M) and Side (S), as well as a pedestrian button input (PB) that controls a crosswalk and a vehicle sensor on the side road. The traffic lights for both roads have three light colors (red, yellow, green).

The default state is **M_Green**. If `VS=1` or `PB=1` and the minimum timer of 60s has elapsed, the program transitions from M_Green to **M_Yellow** and spends 5 seconds in that state. After 5 seconds, it transitions to **All_Red1**, where it spends an additional 5 seconds.

Then, based on the type of request that took place during M_Green:
- If it was a **pedestrian request**, it moves to **W_Green**.
- Otherwise, it transitions to **S_Green**.

If it moves to **S_Green**, it spends 40 seconds in that state, then transitions to **S_Yellow** for 5 seconds. After 5 seconds in S_Yellow, it transitions to **All_Red2**, where it spends another 5 seconds. After 5 seconds, it moves back to its default state (**M_Green**).

However, if it moves to **W_Green** after All_Red1, it spends 40 seconds in W_Green, after which it moves to **All_Red2** and spends 5 seconds in that state before going back to the default state (**M_Green**).

If any pedestrian requests take place during **S_Green**, the requests are queued for the next time it reaches **M_Green**.

The outputs at each state can be observed more clearly in Table 2.

**Table 2: State Output**

| Present State | M_Road | S_Road | Walk |
|---|---|---|---|
| M_Green | Green | Red | Red |
| M_Yellow | Yellow | Red | Red |
| All_Red1 | Red | Red | Red |
| S_Green | Red | Green | Red |
| S_Yellow | Red | Yellow | Red |
| All_Red2 | Red | Red | Red |
| W_Green | Red | Red | Green |

## Timing Behavior

The timer was designed by incrementing the timer at the positive edge of every clock cycle. The clock frequency is the number of clock cycles in one second. So the real value of time spent in the program can be represented by the timer value multiplied by the clock frequency. The default parameter `clk_frequency` is **50,000,000**. As it is a parameter, it can be reset in the testbench to fit the frequency of the clock to accurately match the clock frequency in the testbench.

There are three `reg` variables declared that represent **T5**, **T40**, and **T60** that check if the timer has reached the appropriate time or not; meaning if the timer equals 5 multiplied by `clk_frequency`, then it will be 1, indicating that 5 seconds have passed.

- **T5** for 5-second intervals
- **T40** for 40-second intervals
- **T60** for the 60-second main phase

This approach ensures immediate detection of timeout conditions without additional delay. Moreover, the timer resets on state transition so that the timer starts counting from the beginning once it enters the next state.


## Results

A self-checking testbench with 20 distinct cases was created to validate the RTL design. All the test cases passed successfully and thoroughly cover basic functionality, request handling, timing accuracy, and simultaneous requests.

The waveform of the testbench can be observed in Figure 2.
![Figure 2: Simulation Waveform.](images/waveform.png)

In the waveform, we can observe that the design abides by the design specs specified. The simulation waveform clearly shows correct state transitions. We can see that when `VS=1` at M_Green before the minimum time of 60s, a transition to M_Yellow only occurs after hitting the minimum of 60 seconds. It then continues through the sequence:

```
M_Green -> M_Yellow -> All_Red1 -> S_Green -> S_Yellow -> All_Red2 -> M_Green
```

If a pedestrian button request takes place in S_Green, it is queued until M_Green, and once it reaches M_Green and `T60=1`, it will continue to the following sequence:

```
M_Green -> M_Yellow -> All_Red1 -> W_Green -> All_Red2 -> M_Green
```

If no requests take place while in W_Green, it will stay in M_Green.

Moreover, if `PB=1` and `VS=1` take place simultaneously, the pedestrian request is prioritized, and it will transition as follows:

```
M_Green -> M_Yellow -> All_Red1 -> W_Green -> All_Red2 -> M_Green
```

All of this can be observed clearly in the waveform and is also verified by the self-checking testbench, where all cases have passed and been verified. This can be observed in Figure 4.
![Figure 3: Self-checking testbench.](images/testbench_results.pngg)

The self-checking testbench was implemented by creating a task that takes the actual states, main light, side light, and walk values and compares them with the expected values for each of the 20 tested cases. If any of the values don't match, the case fails and the program finishes. However, if it passes, it moves on to the next test case.