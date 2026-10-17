with Logger;
with Ada.Calendar;
use Ada.Calendar;
with Monitor;
package body Truck is
   task body Truck_Task is
      Is_Unloading : Boolean := False;
      Waiting_Time : Natural := 0;
      Remaining_Amount : Natural := Amount;
      Gen : RandomTruckDelay.Generator;
      X : TruckDelay;
      Arrival : Time;
      Arrived : Boolean := False;
      Next_Check : Time;
   begin
      RandomTruckDelay.Reset (Gen);
      X := RandomTruckDelay.Random (Gen);
      Arrival := Clock + Duration (X);
      loop
         if Waiting_Time > Max_Truck_Waiting_Time then
            Logger.Log (Module => 1, Sender => "Truck" &
            Truck_Id'Image (ID),
            Message => "Waited too long, running away.");
            exit;
         elsif Remaining_Amount = 0 then
            Logger.Log (Module => 1, Sender => "Truck" &
            Truck_Id'Image (ID),
            Message => "Empty,  running away.");
            exit;
         end if;
         select
            accept GetStatus (OutStatus : out Truck_Status) do
               OutStatus.ID := ID;
               OutStatus.Is_Unloading := Is_Unloading;
               OutStatus.Remaining_Amount := Remaining_Amount;
               OutStatus.Waiting_Time := Waiting_Time;
               OutStatus.Arrived := Arrived;
            end GetStatus;
         or
            when Arrived =>
               accept Give_Product (Amount_Taken : Positive) do
                  Remaining_Amount := Remaining_Amount - Amount_Taken;
                  Logger.Log (Module => 1, Sender => "Truck" &
                  Truck_Id'Image (ID),
                  Message => "Gave " & Positive'Image (Amount_Taken) &
                  " of " & Product_Type'Image (Product) &
                  " to unloader");
               end Give_Product;
         or
            when Arrived =>
               accept Check_Amount (Products_Amount : out Natural) do
                  Products_Amount := Remaining_Amount;
               end Check_Amount;
         or
            when Arrived =>
               accept Start_Unloading;
               --  delay 3.0;
               Is_Unloading := True;
               Waiting_Time := 0;
               Logger.Log (Module => 1, Sender => "Truck" &
               Truck_Id'Image (ID),
               Message => "Is being unloaded");
         or 
            when not Arrived =>
               delay until Arrival;
               Arrived := True;
               Next_Check := Clock + Duration (Max_Truck_Waiting_Time / 10);
               Logger.Log (Module => 1, Sender => "Truck" &
               Truck_Id'Image (ID),
               Message => "Arrived delivery number" &
               Truck_Id'Image (ID));
         or
            when Arrived and not Is_Unloading =>
               delay until Next_Check;
               Next_Check := Next_Check + Duration (Max_Truck_Waiting_Time / 10);
               Logger.Log (Module => 1, Sender => "Truck" &
               Truck_Id'Image (ID),
               Message => "Looking for unloader");
               Waiting_Time := Waiting_Time + Max_Truck_Waiting_Time / 10;
         end select;
      end loop;
   end Truck_Task;
end Truck;