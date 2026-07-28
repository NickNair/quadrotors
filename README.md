# quadrotor

Learning drone control and state estimation, using `safe-control-gym` as the base (PyBullet + CasADi).

## What I'm working through

- Modeling / system ID of quadrotor dynamics
- Control: PID, INDI, NMPC, RL
- State estimation: Kalman filter (EKF/UKF) fusing simulated IMU, accel, GPS, OptiTrack

## Layout

- `safe-control-gym/` — the env (PyBullet + CasADi, quadrotor + cartpole, RL benchmark suite)
