with Charger;
with Logger;
with Hub;
with Monitor;
package body Robot is
   task body Robot_Task is
      Finish : Boolean := False;
      Gen : Random.Generator;
      X : Zakres;
      Is_Transporting : Boolean := False;
      Current_Product : Product_Type := Laptop;
      Current_Unloader : Unloading.Unloading_Access;
      Current_Amount : Natural := 0;
      Delivered : Natural := 0;
      Battery_Value : Natural := Max_Battery;
      Unloader_Done : Boolean := False;
      procedure Decrease_Battery is
      begin
         Battery_Value := Battery_Value - Battery_Cost_Per_Stage;
         if Battery_Value <= Low_Battery_Threshold then
            Logger.Log (Module => 2, Sender => "Robot" &
            Robot_Id'Image (ID),
            Message => "Low battery, going to charge.");
            delay 5.0;
            Logger.Log (Module => 2, Sender => "Robot" &
            Robot_Id'Image (ID),
            Message => "Waiting to charge");
            Charger.Charge_Robot (ID, Battery_Value);
            Logger.Log (Module => 2, Sender => "Robot" &
            Robot_Id'Image (ID),
            Message => "Fully charged, going back to work.");
            Battery_Value := Global_Types.Max_Battery;
            delay 5.0;
         end if;
      end Decrease_Battery;
   begin
      Random.Reset (Gen);
      X := Random.Random (Gen);
      while not Finish loop
         if not Is_Transporting then
            select
               --  Geting new order
               accept Transport (
                     Product : Product_Type;
                     Unloader : Unloading.Unloading_Access
                  ) do
                     Current_Unloader := Unloader;
                     Current_Product := Product;
                     Is_Transporting := True;
               end Transport;
            or
               accept Kill do
                  Finish := True;
               end Kill;
            or
               delay 2.0;
               Logger.Log (Module => 2, Sender => "Robot" &
               Robot_Id'Image (ID),
               Message => "Waiting for instructions ");
            end select;
         else
            select
               accept Kill do
                  Finish := True;
               end Kill;
            else
               --  Stage 1 - comming to the unloader
               delay Duration (X);
               X := Random.Random (Gen);
               Decrease_Battery;
               Logger.Log (Module => 2, Sender => "Robot" &
               Robot_Id'Image (ID),
               Message => "Comming to unloader nr." &
               Unloader_Id'Image (Current_Unloader.ID));
               begin
                  Current_Unloader.Take (Max_Amount => Hand_Size,
                  Amount_Taken => Current_Amount, Finished => Unloader_Done);
               exception
                  when Tasking_Error =>
                     Current_Amount := 0;
                     Unloader_Done := True;
               end;
               if Current_Amount > 0 then
                  --  Stage 2 - transporting product to the Hub
                  delay Duration (X);
                  X := Random.Random (Gen);
                  Decrease_Battery;
                  Logger.Log (Module => 2, Sender => "Robot" &
                  Robot_Id'Image (ID),
                  Message => "Transporting" &
                  Positive'Image (Current_Amount) &
                  " x " &
                  Product_Type'Image (Current_Product) &
                  " to Hub.");
                   --  Stage 3 - getting product from unloader
                  delay Duration (X);
                  X := Random.Random (Gen);
                  Decrease_Battery;
                  Hub.Hub_Task.Get (Product_gotten => Current_Product,
                  Count => Current_Amount);
                  Delivered := Delivered + Current_Amount;
                  --  Stage 4 - Transport Completed
                  Logger.Log (Module => 2, Sender => "Robot" &
                  Robot_Id'Image (ID),
                  Message => "Transported" &
                  Positive'Image (Current_Amount) &
                  " x " &
                  Product_Type'Image (Current_Product) &
                  " to Hub.");
               elsif not Unloader_Done then
                  --  Empty case
                  Logger.Log (Module => 2, Sender => "Robot" &
                  Robot_Id'Image (ID),
                  Message => "Unloader is empty");
                  delay Duration (X);
                  X := Random.Random (Gen);
               end if;
               Monitor.Reporter.SetRobotStatus (
                  ID, Current_Amount, Battery_Value,
                  Delivered, Is_Transporting, Current_Product
               );
               if Unloader_Done then
                  Finish := True;
                  --  Try catch, beacuse one robot
                  --  might have been first
                  begin
                     Current_Unloader.Kill;
                  exception
                     when Tasking_Error =>
                        null;
                  end;
               end if;
            end select;
         end if;
      end loop;
      Logger.Log (Module => 2, Sender => "Robot" &
      Robot_Id'Image (ID),
      Message => "Turning off");
   end Robot_Task;
end Robot;