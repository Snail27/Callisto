FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copy project files and restore as distinct layers
COPY ["CallistoBackend/CallistoBackend.csproj", "CallistoBackend/"]
COPY ["CallistoCommon/CallistoCommon.csproj", "CallistoCommon/"]
COPY ["CallistoManager/CallistoManager.csproj", "CallistoManager/"]
RUN dotnet restore "CallistoBackend/CallistoBackend.csproj"

# Copy everything else and build app
COPY . .
WORKDIR "/src/CallistoBackend"
RUN dotnet publish "CallistoBackend.csproj" -c Release -o /app/publish

# final stage/image
FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "CallistoBackend.dll"]
