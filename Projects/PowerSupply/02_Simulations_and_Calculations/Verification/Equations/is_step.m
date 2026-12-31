function y = is_step(t, Ts)
%IS_STEP  True at every time that is a whole number of sample times Ts.
y = abs(t/Ts - round(t/Ts)) < 1e-6;
end
