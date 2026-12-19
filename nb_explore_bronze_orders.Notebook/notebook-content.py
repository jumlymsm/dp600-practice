# Fabric notebook source

# METADATA ********************

# META {
# META   "kernel_info": {
# META     "name": "synapse_pyspark"
# META   },
# META   "dependencies": {
# META     "lakehouse": {
# META       "default_lakehouse": "56b8448b-159a-4952-9c31-b8778d1e695c",
# META       "default_lakehouse_name": "Bronze",
# META       "default_lakehouse_workspace_id": "8636cea8-a44f-41f3-8bd4-ea75975a4417",
# META       "known_lakehouses": [
# META         {
# META           "id": "56b8448b-159a-4952-9c31-b8778d1e695c"
# META         }
# META       ]
# META     }
# META   }
# META }

# CELL ********************

# Welcome to your new notebook
# Type here in the cell editor to add code!


df = spark.read.table("orders")
print(df.count())
df.show(5)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# MARKDOWN ********************

# **Test 1**

# CELL ********************

df.printSchema()

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

spark.sql("DESCRIBE HISTORY orders").select("version","timestamp","operation").show(truncate=False)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

from pyspark.sql import functions as F
clean = (spark.read.table("orders")
         .dropDuplicates(["OrderID"])
         .filter(F.col("Quantity") > 0)
         .withColumn("SalesAmountNZD", F.col("Quantity") * F.col("UnitPriceNZD")))
print(clean.count())
clean.show(5)

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

clean.write.mode("overwrite").format("delta").saveAsTable("Silver.dbo.orders_nb_practice")

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }

# CELL ********************

spark.sql("SELECT COUNT(*) FROM orders VERSION AS OF 0").show()

# METADATA ********************

# META {
# META   "language": "python",
# META   "language_group": "synapse_pyspark"
# META }
