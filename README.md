# 1. Instalar dependências Python
pip install pandas requests streamlit plotly

# 2. Subir o ambiente Hadoop (HDFS) e Apache Hive
docker-compose up -d

# 3. Executar a coleta e gerar o CSV tratado
python coletor_dados.py

# 4. Enviar o arquivo para o HDFS
docker cp dataset_odonto_tratado.csv namenode:/tmp/
docker exec -it namenode hdfs dfs -mkdir -p /user/hive/warehouse/odonto_dados
docker exec -it namenode hdfs dfs -put /tmp/dataset_odonto_tratado.csv /user/hive/warehouse/odonto_dados/

# 5. Executar as consultas analíticas no Hive
docker cp analise_hive.sql hive-server:/tmp/
docker exec -it hive-server beeline -u jdbc:hive2://localhost:10000 -f /tmp/analise_hive.sql

# 6. Iniciar o Dashboard Analítico
streamlit run app.py