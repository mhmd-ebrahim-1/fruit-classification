///////////////////////////////////////////////

///// initializing hardware variables
const int pwm_motor_pin = 10; // motor pins
const int inA_motor_pin = 8;  
const int inB_motor_pin = 9;

#define encoder_PinA 2
#define encoder_PinB 3

const int servo_pin = 13;

//// variables
// motor
int max_pwm = 255;
double target_speed = 0;
double current_speed = 0;

// servo
double target_servo_pos = 100; // DEFAULT POSITION
const int max_servo_pos = 150; // RIGHT LIMIT
const int min_servo_pos = 50;  // LEFT LIMIT

// time variables
const int loop_time = 300;
unsigned long lastMilli = 0;
const byte noCommLoopMax = 10;
unsigned int noCommLoops = 0;

// encoder
const double encoder_Puls_per_cm = 62.5;
double encoder_pulses_in_cmps = (encoder_Puls_per_cm/1000) * loop_time;

// PID
double Kp = 0;
double Ki = 0;
double Kd = 0;

unsigned long currentTime, previousTime;
double elapsedTime, error, lastError, cumError, rateError;

volatile float current_encoder_pulses = 0;
double target_encoder_pulses = 0;
double speed_pwm = 0;

void setup() {

  Serial.begin(115200);
  Serial.setTimeout(10);

  // motor pins
  pinMode(pwm_motor_pin, OUTPUT);
  pinMode(inA_motor_pin, OUTPUT); 
  pinMode(inB_motor_pin, OUTPUT);

  // servo pin
  pinMode(servo_pin, OUTPUT);

  // encoder pins
  pinMode(encoder_PinA, INPUT_PULLUP);
  pinMode(encoder_PinB, INPUT_PULLUP);

  attachInterrupt(digitalPinToInterrupt(encoder_PinA), read_encoder, RISING);

  // ===== Set Servo to Default Position =====
  servo_write(target_servo_pos, servo_pin);
}

void loop() {

  // ===== Serial Communication =====
  if (Serial.available()){
    String Data_cmd = Serial.readString();
    update_cmd(Data_cmd);

    Serial.print(String(current_speed));

    noCommLoops = 0;
  }

  // ===== Main Loop Timing =====
  if((millis()-lastMilli) >= loop_time){

    lastMilli = millis();

    // ===== Speed Calculation =====
    if (abs(current_encoder_pulses) < 2)
      current_speed = 0;
    else
      current_speed = current_encoder_pulses / encoder_pulses_in_cmps;

    // ===== Target Pulses =====
    target_encoder_pulses = target_speed * encoder_pulses_in_cmps;

    // ===== PID Control =====
    computePID();
    set_motor(round(speed_pwm), pwm_motor_pin, inA_motor_pin, inB_motor_pin);

    // ===== Servo Control =====
    servo_write(target_servo_pos, servo_pin);

    // reset encoder
    current_encoder_pulses = 0;

    noCommLoops++;

    // ===== Safety Stop =====
    if (noCommLoops >= noCommLoopMax) {
      target_speed = 0;

      if (noCommLoops == 65535){
        noCommLoops = noCommLoopMax;
      }
    }
  }
}

// ===== Update Command =====
void update_cmd(String input){

  // format: speed,servo,Kp,Ki,Kd,max_pwm
  char separator = ',';
  int maxIndex = input.length() - 1;
  int cmd_index = 0;

  String Value = "";
  
  for(int i= 0 ; i <= maxIndex ; i++){
    
    Value.concat(input[i]);
    
    if (input[i] == separator || i == maxIndex)
    {
        Value.trim();

        if (cmd_index == 0) target_speed = Value.toDouble(); 
        if (cmd_index == 1) target_servo_pos = constrain(Value.toDouble(), min_servo_pos , max_servo_pos);
        if (cmd_index == 2) Kp = Value.toDouble();
        if (cmd_index == 3) Ki = Value.toDouble();
        if (cmd_index == 4) Kd = Value.toDouble();
        if (cmd_index == 5) max_pwm = constrain(Value.toInt(), 0 , 255);
        
        cmd_index++;
        Value = "";
    }
  }
}

// ===== PID =====
void computePID(){

  currentTime = millis();
  elapsedTime = (double)(currentTime - previousTime);

  error = target_encoder_pulses - current_encoder_pulses;

  cumError += error * elapsedTime;
  rateError = (error - lastError) / elapsedTime;

  double output = Kp*error + Ki*cumError + Kd*rateError;

  speed_pwm = constrain(output, -max_pwm, max_pwm);

  previousTime = currentTime;
  lastError = error;
}

// ===== Motor Control =====
void set_motor(int PWM_vel ,int pwm_pin ,int inpA ,int inpB){

  PWM_vel = constrain(PWM_vel, -max_pwm, max_pwm);
  
  if(PWM_vel > 0 ){
    analogWrite(pwm_pin , abs(PWM_vel));
    digitalWrite(inpA , HIGH);
    digitalWrite(inpB , LOW);
  }
  else{
    analogWrite(pwm_pin , abs(PWM_vel));
    digitalWrite(inpA , LOW);
    digitalWrite(inpB , HIGH);
  }
}

// ===== Servo Control =====
void servo_write(int degree, int pin){

  degree = constrain(degree, min_servo_pos, max_servo_pos);

  int val = (degree * 10.25) + 500;
  int cycles = 5;
  
  for(int i = 0; i < cycles; i++){
    digitalWrite(pin, HIGH);
    delayMicroseconds(val);
    digitalWrite(pin, LOW);
    delay(10);
  }
}

// ===== Encoder Interrupt =====
void read_encoder () {
  if (digitalRead(encoder_PinB) == HIGH){
    current_encoder_pulses++;
  } else {
    current_encoder_pulses--;
  }
}

