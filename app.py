import streamlit as st
import pandas as pd
import plotly.express as px

st.set_page_config(page_title="BI Odontologia Estética - Lentes", layout="wide")

st.title("🦷 Inteligência de Mercado: Tendências em Lentes Dentais (Resina vs. Porcelana)")
st.markdown("**Organização Parceira:** Clínica Odontológica Sorriso & Arte (Cenário Extensionista)")

# Carrega os dados processados (simulando a leitura da camada analítica do Hive)
df = pd.read_csv("dataset_odonto_tratado.csv", sep=";")

# KPIs Principais
col1, col2, col3, col4 = st.columns(4)
col1.metric("Total de Menções Analisadas", len(df))
col2.metric("Engajamento Total", f"{df['engajamento'].sum():,}")
col3.metric("Material Mais Citado", df['material_mencionado'].mode()[0])
perc_pos = round((len(df[df['sentimento'] == 'Positivo']) / len(df)) * 100, 1)
col4.metric("Sentimento Positivo", f"{perc_pos}%")

st.divider()

# Gráficos
c1, c2 = st.columns(2)

with c1:
    st.subheader("1. Interesse por Material (Resina vs. Porcelana)")
    fig_mat = px.bar(
        df.groupby('material_mencionado', as_index=False)['engajamento'].agg(['count', 'sum']).reset_index(),
        x='material_mencionado', y='count', color='material_mencionado',
        labels={'material_mencionado': 'Material', 'count': 'Volume de Menções'},
        text_auto=True
    )
    st.plotly_chart(fig_mat, use_container_width=True)

with c2:
    st.subheader("2. Principais Critérios de Decisão dos Pacientes")
    fig_tema = px.pie(
        df, names='tema_principal', hole=0.4,
        title="Distribuição por Tema (Preço, Naturalidade, Durabilidade)"
    )
    st.plotly_chart(fig_tema, use_container_width=True)

c3, c4 = st.columns(2)

with c3:
    st.subheader("3. Análise de Sentimento por Material")
    fig_sent = px.histogram(
        df, x='material_mencionado', color='sentimento', barmode='group',
        labels={'material_mencionado': 'Material', 'count': 'Quantidade'}
    )
    st.plotly_chart(fig_sent, use_container_width=True)

with c4:
    st.subheader("4. Horários de Maior Engajamento")
    df_hora = df.groupby('hora_publicacao', as_index=False)['engajamento'].sum()
    fig_hora = px.line(
        df_hora, x='hora_publicacao', y='engajamento', markers=True,
        labels={'hora_publicacao': 'Hora do Dia (0-23h)', 'engajamento': 'Engajamento Total'}
    )
    st.plotly_chart(fig_hora, use_container_width=True)